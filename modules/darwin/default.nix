{
  config,
  lib,
  nixcordContext,
  pkgs,
  ...
}:
let
  cfg = config.programs.nixcord;
  inherit (nixcordContext) systemActivationScripts;
  asUser = script: ''
    sudo --user=${lib.strings.escapeShellArg cfg.user} -- ${pkgs.runtimeShell} -c ${lib.strings.escapeShellArg script}
  '';
in
{
  _class = "darwin";
  imports = [ ../common.nix ];

  config = lib.modules.mkIf cfg.enable {
    programs.nixcord = {
      homeDirectory = lib.modules.mkDefault (
        lib.trivial.defaultTo "/Users/${cfg.user}" (config.users.users.${cfg.user}.home or null)
      );
      xdgConfigHome = lib.modules.mkDefault "${cfg.homeDirectory}/.config";
    };

    environment.systemPackages = nixcordContext.packages.installed;

    # nix-darwin only runs named stages, after creating the user
    system.activationScripts = lib.modules.mkIf (systemActivationScripts != { }) {
      applications.text = lib.trivial.pipe systemActivationScripts [
        lib.attrsets.attrValues
        (lib.strings.concatMapStringsSep "\n" asUser)
        lib.modules.mkAfter
      ];
    };
  };
}
