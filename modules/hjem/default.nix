{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  common = import ../lib/mkCommonConfig.nix {
    inherit
      config
      lib
      options
      pkgs
      ;
  };
  inherit (common) cfg;

  hjemFile =
    spec:
    let
      path = lib.strings.removePrefix "${config.directory}/" spec.dest;
    in
    lib.attrsets.nameValuePair path (
      {
        source = spec.src;
      }
      // lib.attrsets.optionalAttrs spec.writable {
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
  inherit (common.mkActivationScripts lib.id) setupDorionVencordSettings;
  dorionSetup = pkgs.writeShellScriptBin "nixcord-setup-dorion" setupDorionVencordSettings;
in
{
  _class = "hjem";

  imports = [ ../common.nix ];

  config = lib.modules.mkIf cfg.enable {
    programs.nixcord = common.mkUserConfig {
      inherit (config) user;
      homeDirectory = config.directory;
      xdgConfigHome = config.xdg.config.directory;
      xdgDataHome = config.xdg.data.directory;
    };

    packages = common.packages.installed ++ lib.lists.optional common.dorionNeedsActivation dorionSetup;
    files = lib.attrsets.genAttrs' common.fileSpecs hjemFile;
  };
}
