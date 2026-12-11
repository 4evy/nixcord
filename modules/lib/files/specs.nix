{ lib }:
let
  inherit (import ../discord.nix { inherit lib; }) getDiscordBranches getDiscordConfigDir;

  mkFileSpecs =
    {
      cfg,
      files,
      isQuickCssUsed,
    }:
    let
      inherit (files)
        quickCss
        settings
        themes
        dorionConfig
        legcordSettings
        legcordWeb
        goofcordSettings
        goofcordSupport
        ;
      inherit (cfg)
        configDir
        discord
        dorion
        goofcord
        legcord
        ;

      copy =
        spec:
        {
          writable = false;
        }
        // spec;

      mkSettingsSpecs =
        {
          name,
          client,
          fullSettings,
          clientSettings,
          state,
          quickCssUsed,
        }:
        [
          (copy {
            name = "${name}-settings";
            inherit (client) enable;
            src = fullSettings;
            dest = "${client.configDir}/settings/settings.json";
          })
          (copy {
            name = "${name}-client-settings";
            enable = client.enable && clientSettings != null;
            src = clientSettings;
            dest = "${client.configDir}/settings.json";
          })
          (copy {
            name = "${name}-state";
            enable = client.enable && state != null;
            src = state;
            dest = "${client.configDir}/state.json";
          })
          (copy {
            name = "${name}-quick-css";
            enable = quickCssUsed;
            src = quickCss;
            dest = "${client.configDir}/settings/quickCss.css";
          })
        ];

      quickCssOnDiscord =
        discord.enable
        && isQuickCssUsed (
          if discord.equicord.enable then
            cfg.equicordConfig
          else if discord.vencord.enable then
            cfg.vencordConfig
          else
            { }
        );
      desktopClients = [
        "vesktop"
        "equibop"
      ];

      desktopSettingsSpecs = lib.lists.concatMap (
        name:
        mkSettingsSpecs {
          inherit name;
          client = cfg.${name};
          fullSettings = settings.${name + "SettingsFile"};
          clientSettings = settings.${name + "ClientSettingsFile"};
          state = settings.${name + "StateFile"};
          quickCssUsed = cfg.${name}.enable && isQuickCssUsed cfg.${name + "Config"};
        }
      ) desktopClients;

      discordModSettingsSpecs =
        map
          (
            name:
            copy {
              name = "${name}-settings";
              enable = discord.enable && discord.${name}.enable;
              src = settings.${name + "SettingsFile"};
              dest = "${configDir}/settings/settings.json";
              writable = true;
            }
          )
          [
            "vencord"
            "equicord"
          ];

      sunbirdSpecs =
        let
          inherit (discord.phoenix) sunbird;
        in
        lib.lists.optionals (discord.phoenix.enable && sunbird.enable) (
          [
            (copy {
              name = "sunbird-settings";
              enable = files.sunbirdSettings != null;
              src = files.sunbirdSettings;
              dest = "${sunbird.configDir}/plugins.json";
              writable = true;
            })
          ]
          ++ lib.mapAttrsToList (
            name: src:
            copy {
              src = "${src}";
              name = "sunbird-theme-${name}";
              enable = true;
              dest = "${sunbird.configDir}/themes/${name}.theme.${
                if lib.hasSuffix ".json" (toString src) then "json" else "css"
              }";
              # Sunbird rejects theme symlinks pointing outside its theme directory
              writable = true;
            }
          ) sunbird.config.themes
        );

      legcordWebSpecs = lib.trivial.pipe legcordWeb [
        (lib.attrsets.mapAttrsToList (
          name: build:
          map
            (
              extension:
              copy {
                name = "legcord-${name}-${extension}";
                enable = legcord.enable && build != null;
                src = "${build}/browser.${extension}";
                dest = "${legcord.configDir}/${name}.${extension}";
              }
            )
            [
              "js"
              "css"
            ]
        ))
        lib.lists.concatLists
      ];

      goofcordAssetSpecs =
        let
          asset =
            name: src: dest:
            copy {
              name = "goofcord-${name}";
              enable = true;
              src = "${goofcordSupport}/${src}";
              dest = "${goofcord.configDir}/assets/${dest}";
            };
        in
        lib.lists.optionals (goofcord.enable && goofcordSupport != null) [
          (asset "pre-vencord" "preVencord.js" "PreVencord.js")
          (asset "post-vencord" "postVencord.js" "PostVencord.js")
          (asset "client-mod-js" "clientMod.js" "ClientMod.js")
          (asset "client-mod-css" "clientMod.css" "ClientModStyles.css")
          (asset "quick-css" "quickCss.css" "QuickCSS.css")
          (asset "themes" "themes.css" "Themes.css")
        ];

      themeSpecs = lib.lists.concatMap (
        name:
        lib.lists.optionals cfg.${name}.enable (
          lib.attrsets.mapAttrsToList (
            themeName: path:
            copy {
              name = "${name}-theme-${themeName}";
              enable = true;
              src = path;
              dest = "${cfg.${name}.configDir}/themes/${themeName}.css";
            }
          ) themes
        )
      ) desktopClients;

      oneOffSpecs = [
        (copy {
          name = "discord-quick-css";
          enable = quickCssOnDiscord;
          src = quickCss;
          dest = "${configDir}/settings/quickCss.css";
        })
        (copy {
          name = "dorion-config";
          enable = dorion.enable && dorionConfig != null;
          src = dorionConfig;
          dest = "${dorion.configDir}/config.json";
          # Dorion writes back to its config during startup
          writable = true;
        })
        (copy {
          name = "legcord-settings";
          enable = legcord.enable && legcordSettings != null;
          src = legcordSettings;
          dest = "${legcord.configDir}/storage/settings.json";
          writable = true;
        })
        (copy {
          name = "goofcord-settings";
          enable = goofcord.enable && goofcordSettings != null;
          src = goofcordSettings;
          dest = "${goofcord.configDir}/settings.json";
          writable = true;
        })
      ];

      discordSettingsSpecs =
        let
          branches = getDiscordBranches cfg;
          multipleBranches = builtins.length branches > 1;
        in
        map (
          branch:
          copy {
            name = if multipleBranches then "discord-${branch}-settings" else "discord-settings";
            enable = discord.enable && discord.settings != { };
            src = settings.discordSettingsFile;
            dest = "${getDiscordConfigDir cfg branch}/settings.json";
            writable = true;
          }
        ) branches;

      fileSpecs =
        oneOffSpecs
        ++ discordSettingsSpecs
        ++ discordModSettingsSpecs
        ++ sunbirdSpecs
        ++ desktopSettingsSpecs
        ++ legcordWebSpecs
        ++ goofcordAssetSpecs
        ++ themeSpecs;
    in
    lib.trivial.pipe fileSpecs [
      (lib.lists.filter (spec: spec.enable))
      (map (spec: lib.attrsets.removeAttrs spec [ "enable" ]))
    ];

  mkCopyCommands =
    # Reuse the filtered specs to avoid traversing the options twice
    # Nix memoizes values, not repeated calls with equivalent arguments
    { fileSpecs, command }:
    let
      mkCopy =
        spec:
        "${command} ${
          lib.strings.escapeShellArgs [
            spec.src
            spec.dest
          ]
        }";
    in
    lib.strings.concatMapStringsSep "\n" mkCopy fileSpecs;

in
{
  inherit mkFileSpecs mkCopyCommands;
}
