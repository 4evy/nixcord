{
  cfg,
  lib,
  pkgs,
}:
let
  inherit (cfg.discord.phoenix) sunbird equicord;
  inherit (cfg.config) plugins;
  json = pkgs.formats.json { };

  # Unset switches leave the upstream state alone, even for configured plugins
  switches = lib.trivial.pipe (builtins.attrNames plugins.sunbird) [
    (builtins.filter (name: plugins.sunbird.${name}.enable != null))
    (lib.lists.partition (name: plugins.sunbird.${name}.enable))
  ];
  enabled = switches.right;
  disabled = switches.wrong;
  settings = lib.trivial.pipe plugins.sunbird [
    (lib.attrsets.mapAttrs (_: plugin: builtins.removeAttrs plugin [ "enable" ]))
    (lib.attrsets.filterAttrs (_: prefs: prefs != { }))
  ];

  # User bundles override catalog entries without forcing the catalog lookup
  selectPlugins =
    catalog:
    lib.attrsets.genAttrs enabled (
      name:
      catalog.${name}
        or (throw "Sunbird plugin '${name}' is unavailable on ${pkgs.stdenv.hostPlatform.system}: use a supported catalog ID or provide a bundle in discord.phoenix.sunbird.userPlugins")
    )
    // sunbird.userPlugins;

  # The settings keys must match the filenames installed in the theme directory
  sunbirdThemes = lib.attrsets.mapAttrs (
    name: theme:
    let
      extension = if lib.strings.hasSuffix ".json" (toString theme.file) then "json" else "css";
    in
    theme // { filename = "${name}.theme.${extension}"; }
  ) sunbird.themes;
  themeSettings = lib.attrsets.mapAttrs' (
    _: theme: lib.attrsets.nameValuePair theme.filename theme.settings
  ) (lib.attrsets.filterAttrs (_: theme: theme.settings != { }) sunbirdThemes);
  desktopThemes = plugins.sunbird.desktop-themes or { };
  activeTheme = desktopThemes.theme or "";

  schema = lib.trivial.importJSON ../../plugins/schema/phoenix.json;
  typedSettings = lib.attrsets.concatMapAttrs (
    name: values:
    let
      plugin = schema.${name};
      keys = plugin.settings // {
        enable = "enabled";
      };
    in
    lib.attrsets.mapAttrs' (
      key: lib.attrsets.nameValuePair "plugins.${plugin.upstreamName}.${keys.${key}}"
    ) values
  ) plugins.equicordPhoenix;
  equicordSettings = typedSettings // equicord.settings;
in
{
  sunbirdRuntime =
    if sunbird.package ? withPlugins then
      sunbird.package.withPlugins selectPlugins
    else
      let
        bundles = selectPlugins (
          sunbird.package.plugins or (pkgs.callPackage ../../../pkgs/sunbird/plugins/catalog.nix { }).plugins
        );
      in
      if bundles == { } then
        sunbird.package
      else
        pkgs.callPackage ../../../pkgs/sunbird/plugins/bundle.nix {
          plugins = bundles;
          sunbird = sunbird.package;
        };

  files = {
    inherit sunbirdThemes;
    sunbirdSettings =
      if enabled == [ ] && disabled == [ ] && settings == { } then
        null
      else
        json.generate "sunbird-plugins.json" { inherit enabled disabled settings; };
    sunbirdThemeSettings =
      if (desktopThemes.enable or null) != true || themeSettings == { } then
        null
      else
        json.generate "sunbird-theme-settings.json" (
          {
            settings = themeSettings;
          }
          // lib.attrsets.optionalAttrs (lib.strings.hasPrefix "file:" activeTheme) {
            active = lib.strings.removePrefix "file:" activeTheme;
          }
        );
    phoenixEquicordSettings =
      if equicordSettings == { } then
        null
      else
        json.generate "equicord-phoenix-settings.json" equicordSettings;
  };
}
