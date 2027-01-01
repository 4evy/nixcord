{
  config,
  lib,
  nixcordContext,
  pkgs,
  ...
}:
let
  inherit (nixcordContext)
    activationScripts
    fileCopyCommand
    fileSpecs
    packages
    ;
  files = lib.lists.partition (spec: spec.writable) fileSpecs;

  # Copy only after Home Manager has removed links from older generations
  copyFile =
    spec:
    lib.attrsets.nameValuePair spec.name (
      lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        run ${fileCopyCommand spec}
      ''
    );
  activate =
    name: script:
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${pkgs.writeShellScript "nixcord-${name}" script}
    '';
in
{
  _class = "homeManager";
  imports = [ ../common.nix ];

  # Stylix reads both flags even when Electron is disabled
  # Remove after https://redirect.github.com/nix-community/stylix/pull/2586
  options.programs.nixcord.discord =
    let
      inherit (config.programs.nixcord.discord) electron;
      stylixFlag =
        default:
        lib.options.mkOption {
          inherit default;
          type = lib.types.bool;
          readOnly = true;
          internal = true;
          visible = false;
        };
    in
    {
      enable = stylixFlag electron.enable;
      equicord.enable = stylixFlag (electron.clientMod == "equicord");
    };

  config = lib.modules.mkIf config.programs.nixcord.enable {
    programs.nixcord = {
      user = lib.modules.mkDefault config.home.username;
      homeDirectory = lib.modules.mkDefault config.home.homeDirectory;
      xdgConfigHome = lib.modules.mkDefault config.xdg.configHome;
      discord.phoenix.equicord.configDir = lib.modules.mkDefault "${config.xdg.dataHome}/equicord";
      discord.phoenix.configDir = lib.modules.mkIf pkgs.stdenv.hostPlatform.isLinux (
        lib.modules.mkDefault "${config.xdg.dataHome}/discord-phoenix"
      );
    };

    home = {
      packages = packages.installed;
      file = lib.attrsets.genAttrs' files.wrong (
        spec:
        lib.attrsets.nameValuePair spec.dest (
          {
            source = spec.src;
          }
          // lib.attrsets.optionalAttrs (spec.replaceable or false) {
            force = lib.modules.mkDefault true;
          }
        )
      );
      activation = lib.modules.mkMerge [
        (lib.attrsets.mapAttrs activate activationScripts)
        (lib.attrsets.genAttrs' files.right copyFile)
      ];
    };
  };
}
