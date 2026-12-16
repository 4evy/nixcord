{ lib, pkgs, ... }:
{
  options.programs.nixcord.legcord = {
    enable = lib.options.mkEnableOption "Legcord (being retired upstream; use Discord Phoenix instead)";
    installPackage = lib.options.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to install the Legcord package.";
    };
    package = lib.options.mkPackageOption pkgs "legcord" { };
    configDir = lib.options.mkOption {
      type = lib.types.path;
      description = "Directory containing Legcord's `storage/settings.json` and bundled mods.";
    };
    clientMod = lib.options.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "vencord"
          "equicord"
        ]
      );
      default = null;
      example = "vencord";
      description = "Mod to bundle with Legcord, including `userPlugins`. Null leaves mod management to Legcord.";
    };
    settings = lib.options.mkOption {
      type = lib.types.attrsOf (pkgs.formats.json { }).type;
      default = { };
      description = "Native Legcord preferences written to `storage/settings.json`. Nixcord selects the mod and disables bundle updates when you enable a bundled mod.";
      example = {
        channel = "stable";
        tray = "dynamic";
        minimizeToTray = true;
        hardwareAcceleration = true;
        mods = [ "vencord" ];
        doneSetup = true;
      };
    };
  };
}
