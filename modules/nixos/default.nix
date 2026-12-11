{
  config,
  lib,
  options,
  pkgs,
  ...
}:
{
  _class = "nixos";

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
        fileCopyCommands
        ;

      homeDir = lib.attrsets.attrByPath [ cfg.user "home" ] "/home/${cfg.user}" config.users.users;

      # NixOS provides runuser on the activation PATH
      asUser = script: ''
        runuser --user ${lib.escapeShellArg cfg.user} -- ${pkgs.runtimeShell} -c ${lib.escapeShellArg script}
      '';
      activationScripts = common.mkActivationScripts asUser;
      userActivation = text: {
        deps = [ "users" ];
        inherit text;
        supportsDryActivation = false;
      };
    in
    lib.modules.mkMerge [
      {
        programs.nixcord = {
          homeDirectory = lib.modules.mkDefault homeDir;
          xdgConfigHome = lib.modules.mkDefault "${cfg.homeDirectory}/.config";
          finalPackage = packages.final;
        }
        // mkConfigDirs cfg cfg.xdgConfigHome;

        environment.systemPackages = packages.installed;
      }
      (lib.modules.mkIf cfg.discord.enable {
        system.activationScripts.disableDiscordUpdates = userActivation activationScripts.disableDiscordUpdates;
        system.activationScripts.fixDiscordModules = userActivation activationScripts.fixDiscordModules;
      })
      (lib.modules.mkIf common.dorionNeedsActivation {
        system.activationScripts.setupDorionVencordSettings = userActivation activationScripts.setupDorionVencordSettings;
      })
      (lib.modules.mkIf (fileSpecs != [ ]) {
        system.activationScripts.writeDiscordClientFiles = userActivation (asUser ''
          set -o errexit
          ${fileCopyCommands "${lib.getExe' pkgs.coreutils "install"} -DT --mode=0644 --"}
        '');
      })
    ]
  );
}
