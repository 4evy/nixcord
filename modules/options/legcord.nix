{ lib, pkgs, ... }:
{
  options.programs.nixcord.legcord = {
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
      type = lib.types.attrsOf lib.types.json;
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
