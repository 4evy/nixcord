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
  # Stream the fragments so the settings list is not limited by exec's argv size
  asUser = script: ''
    printf '%s' ${lib.strings.escapeShellArg script} |
      /usr/bin/sudo --user=${lib.strings.escapeShellArg cfg.user} --non-interactive --set-home -- ${pkgs.runtimeShell} -e -s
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

    # This stage follows user creation and app installation; no GUI session is needed
    system.activationScripts = lib.modules.mkIf (systemActivationScripts != { }) {
      applications.text = lib.modules.mkAfter (
        asUser (lib.strings.concatStringsSep "\n" (lib.attrsets.attrValues systemActivationScripts))
      );
    };
  };
}
