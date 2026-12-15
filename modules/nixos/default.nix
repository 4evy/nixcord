{
  config,
  lib,
  nixcordContext,
  pkgs,
  ...
}:
let
  cfg = config.programs.nixcord;
  userActivation = _: script: {
    deps = [ "users" ];
    # NixOS provides runuser on the activation PATH
    text = ''
      runuser --user ${lib.strings.escapeShellArg cfg.user} -- ${pkgs.runtimeShell} -c ${lib.strings.escapeShellArg script}
    '';
  };
in
{
  _class = "nixos";
  imports = [ ../common.nix ];

  config = lib.modules.mkIf cfg.enable {
    programs.nixcord = {
      homeDirectory = lib.modules.mkDefault (config.users.users.${cfg.user}.home or "/home/${cfg.user}");
      xdgConfigHome = lib.modules.mkDefault "${cfg.homeDirectory}/.config";
    };

    environment.systemPackages = nixcordContext.packages.installed;
    system.activationScripts = lib.attrsets.mapAttrs userActivation nixcordContext.systemActivationScripts;
  };
}
