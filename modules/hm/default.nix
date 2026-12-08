{
  config,
  lib,
  options,
  pkgs,
  ...
}:
{
  _class = "homeManager";

  imports = [
    ../common.nix
  ];

  config = lib.modules.mkIf config.programs.nixcord.enable (
    let
      common = import ../lib/mkCommonConfig.nix {
        inherit
          config
          lib
          options
          pkgs
          ;
      };

      inherit (common)
        cfg
        packages
        mkConfigDirs
        fileSpecs
        ;

      install = lib.meta.getExe' pkgs.coreutils "install";

      fileSpecsByWritable = lib.lists.partition (spec: spec.writable) fileSpecs;

      homeFiles = lib.attrsets.genAttrs' fileSpecsByWritable.wrong (
        spec:
        lib.attrsets.nameValuePair spec.dest {
          source = spec.src;
        }
      );
      writableHomeActivations = lib.attrsets.genAttrs' fileSpecsByWritable.right (
        spec:
        lib.attrsets.nameValuePair spec.name (
          lib.hm.dag.entryAfter [ "linkGeneration" ] ''
            run ${install} -DT --mode=644 -- ${
              lib.escapeShellArgs [
                spec.src
                spec.dest
              ]
            }
          ''
        )
      );

      activationScripts = common.mkActivationScripts (
        script:
        lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          if [[ ! -v DRY_RUN ]]; then
            (
              ${script}
            )
          fi
        ''
      );

    in
    lib.modules.mkMerge [
      {
        programs.nixcord = {
          user = lib.modules.mkDefault config.home.username;
          homeDirectory = lib.modules.mkDefault config.home.homeDirectory;
          xdgConfigHome = lib.modules.mkDefault config.xdg.configHome;
        }
        // mkConfigDirs cfg (
          if pkgs.stdenvNoCC.hostPlatform.isDarwin then
            "${cfg.homeDirectory}/Library/Application Support"
          else
            cfg.xdgConfigHome
        );
      }
      {
        programs.nixcord.finalPackage = packages.final;
        programs.nixcord.discord.phoenix.sunbird.pluginsDir =
          lib.modules.mkIf pkgs.stdenv.hostPlatform.isLinux (
            lib.modules.mkDefault "${config.xdg.dataHome}/discord-phoenix/sunbird/plugins"
          );

        home = {
          packages = packages.installed;
          file = homeFiles;
          activation = writableHomeActivations;
        };
      }
      (lib.modules.mkIf cfg.discord.enable {
        home.activation.disableDiscordUpdates = activationScripts.disableDiscordUpdates;
        home.activation.fixDiscordModules = activationScripts.fixDiscordModules;
      })
      (lib.modules.mkIf cfg.dorion.enable {
        home.activation.setupDorionVencordSettings = activationScripts.setupDorionVencordSettings;
      })
    ]
  );
}
