{ lib }:
let
  inherit (import ./schema.nix { inherit lib; })
    isPluginEnabled
    schemaHasOptionPath
    sharedPlugins
    vencordPlugins
    equicordPlugins
    clientSchemaFor
    clientHasOptionPath
    getEnabledClients
    ;
  inherit (import ../config/config.nix { inherit lib; }) configFromOptions;

  mkPluginKit =
    {
      cfg,
      configOptions,
      include ? _: true,
    }:
    let
      # Only Vencord and Equicord settings enter the web mod normalizers
      configuredConfig = configFromOptions include (
        builtins.removeAttrs configOptions [ "themes" ]
        // {
          plugins = builtins.removeAttrs configOptions.plugins [
            "moonlight"
            "sunbird"
            "equicordPhoenix"
          ];
        }
      );
      normalizers = lib.attrsets.genAttrs [ "vencord" "equicord" ] (
        client:
        import ../normalization/normalization.nix {
          inherit lib client;
          inherit (cfg) parseRules;
          extraPlugins = cfg.extraConfig.plugins or { };
        }
      );
      inherit (normalizers.vencord) mkVencordCfg pluginName;
      sharedPluginNames = builtins.attrNames sharedPlugins;
      vencordPluginNames = builtins.attrNames vencordPlugins;
      equicordPluginNames = builtins.attrNames equicordPlugins;

      deprecated = lib.trivial.importJSON ../../plugins/deprecated.json;
      migrations = lib.trivial.importJSON ../../plugins/migrations.json;

      activePluginNamesByLowercase = lib.attrsets.genAttrs' (
        sharedPluginNames ++ vencordPluginNames ++ equicordPluginNames
      ) (name: lib.attrsets.nameValuePair (lib.strings.toLower name) name);
      allDeprecatedPluginNameMigrations = lib.attrsets.mapAttrs (
        _: value: activePluginNamesByLowercase.${lib.strings.toLower value.to} or value.to
      ) deprecated.renames;
      deprecatedPluginNameMigrations = lib.attrsets.filterAttrs (
        oldName: newName: oldName != newName
      ) allDeprecatedPluginNameMigrations;
      generatedPluginNameMigrations = lib.trivial.pipe migrations.renames [
        (lib.lists.filter (
          migration:
          builtins.length migration.from == 2
          && builtins.elemAt migration.from 1 == "enable"
          && builtins.length migration.to >= 1
        ))
        (
          migrations:
          lib.attrsets.genAttrs' migrations (
            migration:
            lib.attrsets.nameValuePair (builtins.elemAt migration.from 0) (builtins.elemAt migration.to 0)
          )
        )
      ];

      pluginsOf = attrs: attrs.plugins or { };
      # Compare plugin names after normalization, just as in generated settings
      # Keep each client's overrides independent of the others
      clientConfigsFor =
        baseConfig:
        let
          normalizePlugins = attrs: (mkVencordCfg { plugins = pluginsOf attrs; }).plugins;
          shared = lib.attrsets.recursiveUpdate (normalizePlugins baseConfig) (
            normalizePlugins cfg.extraConfig
          );
        in
        map (overrides: { plugins = lib.attrsets.recursiveUpdate shared (normalizePlugins overrides); }) (
          lib.lists.optional (
            cfg.discord.electron.enable && cfg.discord.electron.clientMod == "vencord"
          ) cfg.vencordConfig
          ++ lib.lists.optional (
            cfg.discord.electron.enable && cfg.discord.electron.clientMod == "equicord"
          ) cfg.equicordConfig
          ++ lib.lists.optional cfg.vesktop.enable cfg.vesktopConfig
          ++ lib.lists.optional cfg.equibop.enable cfg.equibopConfig
          ++ lib.lists.optional cfg.goofcord.enable cfg.goofcordConfig
          ++ lib.lists.optional (cfg.legcord.enable || cfg.dorion.enable) { }
          ++ lib.lists.optional cfg.browser.enable cfg.browser.extraConfig
        );

      clientConfigs = clientConfigsFor configuredConfig;
      freeformClientConfigs = clientConfigsFor { };

      pluginNameMigrations = deprecatedPluginNameMigrations // generatedPluginNameMigrations;
      deprecatedPluginKeys = lib.attrsets.mapAttrs (oldName: _: pluginName oldName) pluginNameMigrations;

      filterPluginAttrs =
        schema: attrs:
        let
          settingSchemas = schema.settings or { };
        in
        lib.trivial.pipe attrs [
          (builtins.intersectAttrs (settingSchemas // { enable = null; }))
          (lib.attrsets.mapAttrs (
            name: value:
            if
              name != "enable"
              && builtins.isAttrs value
              && builtins.hasAttr name settingSchemas
              && settingSchemas.${name} ? settings
            then
              filterPluginAttrs settingSchemas.${name} value
            else
              value
          ))
        ];

      # A value already set under the new key wins over its legacy alias
      mergeRenamed =
        old: new:
        if builtins.isAttrs old && builtins.isAttrs new then lib.attrsets.recursiveUpdate old new else new;

      migrateAttrByPath =
        from: to: attrs:
        let
          # The caller has checked that the source path exists
          withoutOld = lib.attrsets.updateManyAttrsByPath [
            {
              path = lib.lists.init from;
              update = parent: lib.attrsets.removeAttrs parent [ (lib.lists.last from) ];
            }
          ] attrs;
          oldValue = lib.attrsets.getAttrFromPath from attrs;
          mergedValue =
            if lib.attrsets.hasAttrByPath to attrs then
              mergeRenamed oldValue (lib.attrsets.getAttrFromPath to attrs)
            else
              oldValue;
        in
        lib.attrsets.recursiveUpdate withoutOld (lib.attrsets.setAttrByPath to mergedValue);

      migrateDeprecatedPluginNamesFor =
        clientSchema: plugins:
        let
          migratePlugin =
            plugins: oldName:
            let
              newName = allDeprecatedPluginNameMigrations.${oldName};
            in
            if
              builtins.hasAttr oldName clientSchema
              || !(builtins.hasAttr newName clientSchema)
              || !(builtins.hasAttr oldName plugins)
            then
              plugins
            else
              let
                oldValue = plugins.${oldName};
                mergedValue = if plugins ? ${newName} then mergeRenamed oldValue plugins.${newName} else oldValue;
              in
              lib.attrsets.removeAttrs (plugins // { ${newName} = mergedValue; }) [ oldName ];
        in
        lib.lists.foldl' migratePlugin plugins (builtins.attrNames allDeprecatedPluginNameMigrations);

      migrateFreeformConfigFor =
        client: configAttrs:
        let
          plugins = pluginsOf configAttrs;
          migrateOption =
            plugins: migration:
            if
              !(lib.attrsets.hasAttrByPath migration.from plugins)
              || clientHasOptionPath client migration.from
              || !(clientHasOptionPath client migration.to)
            then
              plugins
            else
              migrateAttrByPath migration.from migration.to plugins;
        in
        if plugins == { } then
          configAttrs
        else
          configAttrs
          // {
            plugins = lib.trivial.pipe plugins [
              (migrateDeprecatedPluginNamesFor (clientSchemaFor client))
              (
                renamed:
                lib.lists.foldl' migrateOption renamed (
                  migrations.renames ++ (migrations.identifierRenames or [ ]) ++ (migrations.clientRenames or [ ])
                )
              )
            ];
          };

      collectDeprecatedPlugins =
        configAttrs:
        let
          plugins = pluginsOf configAttrs;
        in
        if plugins == { } then
          [ ]
        else
          builtins.filter (
            oldName:
            let
              key = deprecatedPluginKeys.${oldName};
            in
            isPluginEnabled (plugins.${key} or null) && key != pluginName pluginNameMigrations.${oldName}
          ) (builtins.attrNames deprecatedPluginKeys);

      vencordOnlyMask = lib.attrsets.removeAttrs vencordPlugins (
        sharedPluginNames ++ equicordPluginNames
      );
      equicordOnlyMask = lib.attrsets.removeAttrs equicordPlugins (
        sharedPluginNames ++ vencordPluginNames
      );

      collectEnabledExclusivePlugins =
        exclusiveMask:
        let
          keys = lib.attrsets.mapAttrs (name: _: pluginName name) exclusiveMask;
          names = builtins.attrNames keys;
        in
        configAttrs:
        let
          plugins = pluginsOf configAttrs;
        in
        builtins.filter (name: isPluginEnabled (plugins.${keys.${name}} or null)) names;

      collectEnabledEquicordOnlyPlugins = collectEnabledExclusivePlugins equicordOnlyMask;
      collectEnabledVencordOnlyPlugins = collectEnabledExclusivePlugins vencordOnlyMask;

      filterPluginsFor =
        client: configAttrs:
        let
          schema = clientSchemaFor client;
        in
        configAttrs
        // {
          plugins = lib.trivial.pipe (pluginsOf configAttrs) [
            (builtins.intersectAttrs schema)
            (lib.attrsets.mapAttrs (name: filterPluginAttrs schema.${name}))
          ];
        };

      # Normalize each layer before merging so upstream spellings and Nix
      # aliases resolve to one key, with the most specific definition winning
      freeform =
        client: attrs: normalizers.${client}.mkVencordCfg (migrateFreeformConfigFor client attrs);
      baseConfigs = lib.attrsets.genAttrs [ "vencord" "equicord" ] (
        client:
        lib.trivial.pipe configuredConfig [
          (filterPluginsFor client)
          normalizers.${client}.mkVencordCfg
          (base: lib.attrsets.recursiveUpdate base (freeform client cfg.extraConfig))
        ]
      );
      mkFullConfig =
        client: overrides: lib.attrsets.recursiveUpdate baseConfigs.${client} (freeform client overrides);
    in
    {
      enabledClients = getEnabledClients cfg;

      inherit
        mkVencordCfg
        baseConfigs
        clientConfigs
        freeformClientConfigs
        pluginNameMigrations
        pluginName
        collectDeprecatedPlugins
        collectEnabledEquicordOnlyPlugins
        collectEnabledVencordOnlyPlugins
        mkFullConfig
        ;
    };

in
{
  inherit isPluginEnabled schemaHasOptionPath mkPluginKit;
  inherit (import ./assertions.nix { inherit lib; }) mkAssertions;
}
