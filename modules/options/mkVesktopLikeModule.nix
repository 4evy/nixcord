{
  moduleName,
  modName,
  nullPackageOnDarwin ? false,
}:
{
  lib,
  pkgs,
  ...
}:
let
  displayName = lib.strings.toSentenceCase moduleName;
  jsonAttrs = lib.types.attrsOf (pkgs.formats.json { }).type;
in
{
  options.programs.nixcord.${moduleName} = {
    enable = lib.options.mkEnableOption displayName;

    installPackage = lib.options.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to install the final ${displayName} package.";
    };

    package =
      lib.options.mkPackageOption pkgs displayName {
        default = moduleName;
        nullable = nullPackageOnDarwin;
      }
      // lib.attrsets.optionalAttrs nullPackageOnDarwin {
        default = if pkgs.stdenvNoCC.hostPlatform.isDarwin then null else pkgs.${moduleName} or null;
        defaultText = lib.options.literalExpression "if pkgs.stdenvNoCC.hostPlatform.isDarwin then null else pkgs.${moduleName} or null";
      };

    "useSystem${modName}" = lib.options.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to load Nixcord's ${modName} package in place of the client's bundled mod.";
    };

    configDir = lib.options.mkOption {
      type = lib.types.path;
      description = ''
        Directory containing ${displayName}'s client preferences and mod settings.
        Activation replaces the mod settings and any declared preferences or
        state, including changes saved by ${displayName}. Leave `settings` and
        `state` empty to keep those two files unmanaged.
      '';
    };

    settings = lib.options.mkOption {
      type = jsonAttrs;
      default = { };
      description = "Native ${displayName} preferences written to `settings.json`. Put plugin settings in `config.plugins` or `${moduleName}Config.plugins`.";
    };

    state = lib.options.mkOption {
      type = jsonAttrs;
      default = { };
      description = "Client state written to ${displayName}'s `state.json`.";
    };

    autoscroll.enable = lib.options.mkEnableOption "middle-click autoscrolling for ${displayName}";
  };
}
