{
  config,
  lib,
  nixcordContext,
  pkgs,
  specialArgs,
  ...
}:
let
  inherit (nixcordContext) activationScripts fileSpecs packages;

  homePrefix = lib.strings.normalizePath "${config.directory}/";
  byPath = builtins.groupBy (
    spec: lib.strings.removePrefix homePrefix (lib.strings.normalizePath spec.dest)
  ) fileSpecs;

  hjemFile =
    path: specs:
    let
      spec = builtins.head specs;
    in
    assert lib.asserts.assertMsg (builtins.length specs == 1) (
      "Nixcord: conflicting Hjem files at ${path}: ${
        lib.strings.concatMapStringsSep ", " (s: s.name) specs
      }. Set distinct configDir values."
    );
    {
      source = spec.src;
    }
    // lib.attrsets.optionalAttrs (spec.writable || spec.replaceable or false) {
      type = "copy";
      permissions = lib.modules.mkDefault "0644";
    }
    # Hjem targets must be relative, even for XDG roots outside the home
    // lib.attrsets.optionalAttrs (lib.strings.hasPrefix "/" path) {
      relativeTo = builtins.dirOf path;
      target = builtins.baseNameOf path;
    };

  # Only NixOS maps a null linker to symlink-only tmpfiles rules
  usesTmpfiles =
    specialArgs ? osOptions.systemd.user.tmpfiles.users && specialArgs.osConfig.hjem.linker == null;
  needsCopy =
    path:
    let
      file = config.files.${path};
    in
    file.enable && file.type == "copy";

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
    files = lib.attrsets.mapAttrs hjemFile byPath;
    assertions = lib.lists.optional usesTmpfiles {
      assertion = !builtins.any needsCopy (builtins.attrNames byPath);
      message = ''
        Nixcord needs writable settings, but hjem.linker = null creates only
        symlinks. Remove that setting to use Hjem's default linker.
      '';
    };
  };
}
