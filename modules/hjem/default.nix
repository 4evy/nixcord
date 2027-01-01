{
  config,
  lib,
  nixcordContext,
  pkgs,
  ...
}:
let
  inherit (nixcordContext) activationScripts fileSpecs packages;

  hjemFile =
    spec:
    let
      path = lib.strings.removePrefix "${config.directory}/" spec.dest;
    in
    lib.attrsets.nameValuePair path (
      {
        source = spec.src;
      }
      // lib.attrsets.optionalAttrs (spec.writable || spec.replaceable or false) {
        type = "copy";
        permissions = "0644";
      }
      # Hjem targets must be relative, even for XDG roots outside the home
      // lib.attrsets.optionalAttrs (lib.strings.hasPrefix "/" path) {
        relativeTo = builtins.dirOf path;
        target = builtins.baseNameOf path;
      }
    );

  # Hjem has no activation hook for the fallback used by external clients
  dorionSetup = pkgs.writeShellScriptBin "nixcord-setup-dorion" activationScripts.setupDorionVencordSettings;
in
{
  _class = "hjem";

  imports = [ ../common.nix ];

  config = lib.modules.mkIf config.programs.nixcord.enable {
    programs.nixcord = {
      user = lib.modules.mkDefault config.user;
      homeDirectory = lib.modules.mkDefault config.directory;
      xdgConfigHome = lib.modules.mkDefault config.xdg.config.directory;
      discord.phoenix.equicord.configDir = lib.modules.mkDefault "${config.xdg.data.directory}/equicord";
      discord.phoenix.configDir = lib.modules.mkIf pkgs.stdenv.hostPlatform.isLinux (
        lib.modules.mkDefault "${config.xdg.data.directory}/discord-phoenix"
      );
    };

    packages =
      packages.installed
      ++ lib.lists.optional (activationScripts ? setupDorionVencordSettings) dorionSetup;
    files = lib.attrsets.genAttrs' fileSpecs hjemFile;
  };
}
