{
  config,
  lib,
  options,
  pkgs,
  ...
}:
{
  _class = "darwin";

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

      homeDir = lib.trivial.defaultTo "/Users/${cfg.user}" (
        lib.attrsets.attrByPath [ cfg.user "home" ] null config.users.users
      );
      # Derive defaults from the resolved option so user overrides propagate
      basePath = "${cfg.homeDirectory}/Library/Application Support";

      asUser = script: ''
        sudo --user=${lib.escapeShellArg cfg.user} -- ${pkgs.runtimeShell} -c ${lib.escapeShellArg script}
      '';
      activationScripts = common.mkActivationScripts asUser;

    in
    lib.modules.mkMerge [
      {
        programs.nixcord = (mkConfigDirs cfg basePath) // {
          homeDirectory = lib.modules.mkDefault homeDir;
          xdgConfigHome = lib.modules.mkDefault "${cfg.homeDirectory}/.config";
        };
      }
      {
        programs.nixcord.finalPackage = packages.final;

        environment.systemPackages = packages.installed;
      }
      (lib.modules.mkIf cfg.discord.enable {
        # nix-darwin executes a fixed set of activation stages; custom
        # activation attribute names are not included in the final script.
        system.activationScripts.applications.text = lib.modules.mkAfter ''
          ${activationScripts.disableDiscordUpdates}
          ${activationScripts.fixDiscordModules}
        '';
      })
      (lib.modules.mkIf (fileSpecs != [ ]) {
        system.activationScripts.applications.text = lib.modules.mkAfter (asUser fileCopyCommands);
      })
      (lib.modules.mkIf common.dorionNeedsActivation {
        system.activationScripts.applications.text = lib.modules.mkAfter activationScripts.setupDorionVencordSettings;
      })
    ]
  );
}
