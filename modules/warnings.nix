# Shared validation: warnings for deprecated/renamed plugins and assertions
# for mutually-exclusive client options.
{
  config,
  lib,
  nixcordContext,
  options,
  pkgs,
  ...
}:
let
  cfg = config.programs.nixcord;
  inherit (cfg.discord) electron phoenix;
  hasTarget =
    electron.enable
    || phoenix.enable
    || builtins.any (name: cfg.${name}.enable) [
      "vesktop"
      "equibop"
      "goofcord"
      "dorion"
      "legcord"
      "browser"
    ];

  inherit (import ./lib { inherit lib; })
    isPluginEnabled
    hasNonDefaultDefinition
    mkAssertions
    branchDirName
    getPrimaryDiscordBranch
    getDiscordConfigDirs
    packageSupportsOverride
    ;
  inherit (nixcordContext) pluginKit;
  inherit (pluginKit)
    pluginNameMigrations
    freeformClientConfigs
    collectDeprecatedPlugins
    ;

  deprecatedTypedPlugins = lib.trivial.pipe pluginNameMigrations [
    (lib.attrsets.filterAttrs (
      oldName: _:
      let
        oldEnableOption = options.programs.nixcord.config.plugins.${oldName}.enable or null;
      in
      isPluginEnabled (cfg.config.plugins.${oldName} or null)
      && lib.options.isOption oldEnableOption
      && oldEnableOption.isDefined
    ))
    lib.attrsets.attrNames
  ];

  deprecatedPluginsSorted = lib.trivial.pipe freeformClientConfigs [
    (lib.lists.concatMap collectDeprecatedPlugins)
    (freeform: deprecatedTypedPlugins ++ freeform)
    (
      names:
      lib.attrsets.genAttrs' names (name: lib.attrsets.nameValuePair (pluginKit.pluginName name) name)
    )
    builtins.attrValues
  ];

  discordConfigDirs = getDiscordConfigDirs cfg;

  generateMigrationWarning =
    oldName:
    let
      newName = pluginNameMigrations.${oldName};
    in
    "'${oldName}' has been renamed to '${newName}'. The old name will continue to work for now but will be removed in a future update. Please update your config to use '${newName}'.";
in
{
  config = lib.modules.mkIf cfg.enable {
    warnings =
      lib.lists.map generateMigrationWarning deprecatedPluginsSorted
      ++ lib.lists.optional cfg.legcord.enable ''
        Legcord is being retired and will stop working when Discord retires
        its current web app. Switch to another client before then.
        Discord Phoenix setup: https://4evy.github.io/nixcord/#sec-phoenix
        Legcord announcement: https://pzurek.dev/blog/the-end-of-legcord/
      ''
      ++
        lib.lists.optional
          (
            pkgs.stdenvNoCC.hostPlatform.isDarwin
            && electron.enable
            && electron.installPackage
            && phoenix.enable
            && phoenix.installPackage
            && builtins.elem (cfg.finalPackage.phoenix.selectedChannel or null) electron.branches
          )
          ''
            Electron and Phoenix on the same macOS channel share a bundle ID
            and register discord://. Launch Services may open the wrong client.
            Choose different channels or set installPackage = false for one
            and launch it by its finalPackage path.
          ''
      ++ lib.lists.optional (!hasTarget) ''
        programs.nixcord is enabled, but no client is enabled. No packages or settings will be installed.
        Set programs.nixcord.discord.electron.enable = true; or programs.nixcord.discord.phoenix.enable = true;
        or enable an alternative client such as programs.nixcord.vesktop or programs.nixcord.browser.
      ''
      ++
        lib.lists.optional
          (
            hasTarget
            && !(electron.enable && electron.clientMod == "moonlight")
            && (
              (
                hasNonDefaultDefinition options.programs.nixcord.config.plugins.moonlight
                && cfg.config.plugins.moonlight != { }
              )
              || cfg.moonlight.settings != { }
            )
          )
          ''
            Moonlight settings have no active runtime. Set programs.nixcord.discord.electron.enable = true;
            and programs.nixcord.discord.electron.clientMod = "moonlight"; to use them.
          ''
      ++
        lib.lists.optional
          (
            hasTarget
            && !(phoenix.enable && phoenix.clientMod == "sunbird")
            && (
              (
                hasNonDefaultDefinition options.programs.nixcord.config.plugins.sunbird
                && cfg.config.plugins.sunbird != { }
              )
              || phoenix.sunbird.userPlugins != { }
              || phoenix.sunbird.themes != { }
            )
          )
          ''
            Sunbird settings have no active runtime. Set programs.nixcord.discord.phoenix.enable = true;
            and programs.nixcord.discord.phoenix.clientMod = "sunbird"; to use them.
          ''
      ++
        lib.lists.optional
          (
            hasTarget
            && !(phoenix.enable && phoenix.clientMod == "equicord")
            && (
              (
                hasNonDefaultDefinition options.programs.nixcord.config.plugins.equicordPhoenix
                && cfg.config.plugins.equicordPhoenix != { }
              )
              || phoenix.equicord.settings != { }
            )
          )
          ''
            Equicord-2 settings have no active runtime. Set programs.nixcord.discord.phoenix.enable = true;
            and programs.nixcord.discord.phoenix.clientMod = "equicord"; to use them.
          ''
      ++
        lib.lists.optional
          (
            electron.enable && electron.krisp.enable && !(packageSupportsOverride electron.package "withKrisp")
          )
          ''
            programs.nixcord.discord.electron.krisp.enable is enabled, but the selected Discord package does not expose the withKrisp patch override. Krisp patching will be skipped for this package.
          '';

    assertions = mkAssertions cfg pluginKit ++ [
      {
        assertion =
          !electron.enable
          || electron.appDataDir == null
          || (pkgs.stdenvNoCC.hostPlatform.isDarwin && packageSupportsOverride electron.package "appDataDir");
        message = "programs.nixcord.discord.electron.appDataDir requires Nixcord's Discord package on macOS.";
      }
      {
        assertion =
          !electron.enable
          || !pkgs.stdenvNoCC.hostPlatform.isDarwin
          || !(packageSupportsOverride electron.package "appDataDir")
          ||
            builtins.baseNameOf (toString electron.configDir) == branchDirName.${getPrimaryDiscordBranch cfg};
        message = "programs.nixcord.discord.electron.configDir must end with the primary Discord branch's directory name on macOS; set discord.electron.appDataDir to change its parent directory.";
      }
      {
        assertion = !electron.enable || lib.lists.allUnique discordConfigDirs;
        message = ''
          programs.nixcord.discord.electron.branches resolve multiple branches to the same Discord config directory: ${lib.strings.concatStringsSep ", " discordConfigDirs}. Set programs.nixcord.discord.electron.configDir to a directory for the first branch that does not overlap another branch's standard directory.
        '';
      }
    ];
  };
}
