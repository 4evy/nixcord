# Build packages, settings, and file specifications for all platform modules
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  cfg = config.programs.nixcord;

  inherit (import ../. { inherit lib; })
    applyPostPatch
    mkBrowserBuild
    hasNonDefaultDefinition
    mkIsQuickCssUsed
    mkPluginKit
    mkDorionConfigAttrs
    mkSettingsFiles
    mkThemeFile
    mkInstalledPackages
    mkFileSpecs
    installFile
    ;

  inherit (pkgs.callPackage ../packages/packages.nix { inherit lib; }) mkFinalPackages;

  pluginKit = mkPluginKit {
    inherit cfg;
    configOptions = options.programs.nixcord.config;
  };

  inherit (pluginKit) mkVencordCfg mkFullConfig baseConfigs;
  fullConfigs = {
    vencordFullConfig = mkFullConfig "vencord" cfg.vencordConfig;
    equicordFullConfig = mkFullConfig "equicord" cfg.equicordConfig;
    vesktopFullConfig = mkFullConfig "vencord" cfg.vesktopConfig;
    equibopFullConfig = mkFullConfig "equicord" cfg.equibopConfig;
    goofcordFullConfig = mkFullConfig cfg.goofcord.clientMod cfg.goofcordConfig;
  };

  # Stock desktop builds already include the manifest. Browser builds
  # replace installPhase and still need the post-install hook
  desktopMod =
    pkg:
    if
      cfg.userPlugins == { } && (pkg.installsPackageJson or pkg.passthru.installsPackageJson or false)
    then
      pkg
    else
      applyPostPatch { inherit cfg pkg; };
  vencord = desktopMod cfg.vencord.package;
  equicord = desktopMod cfg.equicord.package;

  isQuickCssUsed = mkIsQuickCssUsed cfg;

  jsonFormat = pkgs.formats.json { };

  quickCss = pkgs.writeText "quickcss.css" cfg.quickCss;

  settings = mkSettingsFiles { inherit pkgs cfg fullConfigs; };
  themes = lib.attrsets.mapAttrs (mkThemeFile { inherit pkgs; }) cfg.config.themes;

  dorionSettings = mkDorionConfigAttrs cfg;
  dorionVencord =
    cfg.dorion.enable
    && builtins.isList dorionSettings.client_mods
    && builtins.elem "Vencord" dorionSettings.client_mods;
  patchDorion = dorionVencord && cfg.dorion.package ? cargoDeps && cfg.dorion.package ? overrideAttrs;
  # Prebuilt and separately installed clients may lack the startup patch
  dorionNeedsActivation = dorionVencord && (!cfg.dorion.installPackage || !patchDorion);
  dorionAttrs =
    dorionSettings
    // lib.attrsets.optionalAttrs patchDorion {
      nixcord_vencord_settings = baseConfigs.vencord;
    };

  dorionConfig =
    if cfg.dorion.enable then
      jsonFormat.generate "dorion-config${lib.strings.optionalString patchDorion "-with-VencordSettings"}.json" dorionAttrs
    else
      null;

  legcordWeb = lib.attrsets.genAttrs [ "vencord" "equicord" ] (
    client:
    if cfg.legcord.enable && cfg.legcord.clientMod == client then
      import ../legcord/legcord.nix { inherit lib pkgs; } {
        inherit client themes;
        browserBuild = mkBrowserBuild { inherit cfg client; };
        settings = baseConfigs.${client};
        quickCss = if hasNonDefaultDefinition options.programs.nixcord.quickCss then cfg.quickCss else null;
      }
    else
      null
  );

  # Bundled Legcord mods must use the Nix-built files and skip bundle updates
  legcordAttrs =
    let
      inherit (cfg) legcord;
      bundledMods = lib.lists.optional (legcord.clientMod != null) legcord.clientMod;
      autoSettings = lib.attrsets.optionalAttrs (bundledMods != [ ]) (
        lib.attrsets.genAttrs [ "mods" "noBundleUpdates" ] (
          name: lib.lists.unique ((legcord.settings.${name} or [ ]) ++ bundledMods)
        )
      );
    in
    legcord.settings // autoSettings // { doneSetup = true; };

  legcordSettings =
    if cfg.legcord.enable then jsonFormat.generate "legcord-config.json" legcordAttrs else null;

  goofcord = import ../goofcord.nix {
    inherit
      lib
      pkgs
      cfg
      themes
      ;
    fullConfig = fullConfigs.goofcordFullConfig;
    browserBuild = mkBrowserBuild {
      inherit cfg;
      client = cfg.goofcord.clientMod;
    };
    quickCss =
      if isQuickCssUsed cfg.goofcordConfig then quickCss else pkgs.writeText "goofcord-quickcss.css" "";
  };

  finalPackages = mkFinalPackages {
    inherit
      cfg
      vencord
      equicord
      sunbirdRuntime
      patchDorion
      ;
    goofcord = goofcord.package;
  };

  packages = {
    inherit vencord equicord;
    final = finalPackages;
    installed = mkInstalledPackages cfg finalPackages;
  };

  configs = fullConfigs // goofcord.configs // { inherit dorionAttrs legcordAttrs; };

  inherit (cfg.discord.phoenix) sunbird;
  sunbirdPlugins = cfg.config.plugins.sunbird;
  # An unset enable flag leaves the plugin's upstream state alone
  selectedPlugins = lib.trivial.pipe sunbirdPlugins [
    builtins.attrNames
    (builtins.filter (name: sunbirdPlugins.${name}.enable != null))
    (lib.lists.partition (name: sunbirdPlugins.${name}.enable))
  ];
  sunbirdRuntime =
    let
      # User bundles override catalog entries without forcing the catalog lookup
      selectPlugins =
        catalog:
        lib.attrsets.genAttrs selectedPlugins.right (
          name:
          catalog.${name}
            or (throw "Sunbird plugin '${name}' is unavailable on ${pkgs.stdenv.hostPlatform.system}: use a supported catalog ID or provide a bundle in discord.phoenix.sunbird.userPlugins")
        )
        // sunbird.userPlugins;
    in
    if sunbird.package ? withPlugins then
      sunbird.package.withPlugins selectPlugins
    else
      let
        plugins = selectPlugins (
          sunbird.package.plugins or (pkgs.callPackage ../../../pkgs/sunbird/plugins/catalog.nix { }).plugins
        );
      in
      if plugins == { } then
        sunbird.package
      else
        pkgs.callPackage ../../../pkgs/sunbird/plugins/bundle.nix {
          inherit plugins;
          sunbird = sunbird.package;
        };

  sunbirdSettings =
    let
      settings = lib.trivial.pipe sunbirdPlugins [
        (lib.attrsets.mapAttrs (_: plugin: builtins.removeAttrs plugin [ "enable" ]))
        (lib.attrsets.filterAttrs (_: prefs: prefs != { }))
      ];
      enabled = selectedPlugins.right;
      disabled = selectedPlugins.wrong;
    in
    if enabled == [ ] && disabled == [ ] && settings == { } then
      null
    else
      jsonFormat.generate "sunbird-plugins.json" { inherit enabled disabled settings; };
  sunbirdThemeSettings =
    let
      settings = lib.attrsets.mapAttrs' (name: value: {
        name =
          let
            extension = if lib.strings.hasSuffix ".json" (builtins.toString value.file) then "json" else "css";
          in
          "${name}.theme.${extension}";
        value = value.settings;
      }) (lib.attrsets.filterAttrs (_: v: (v.settings or { }) != { }) sunbird.themes);

      themeSettings = lib.attrsets.optionalAttrs (settings != { }) (
        {
          inherit settings;
        }
        // (
          let
            theme = cfg.config.plugins.sunbird.desktop-themes.theme or "";
            file = lib.strings.removePrefix "file:" theme;
          in
          lib.attrsets.optionalAttrs (theme != file) { active = file; }
        )
      );
      enable = cfg.config.plugins.sunbird.desktop-themes.enable or false;
    in
    if enable == null || !enable || themeSettings == { } then
      null
    else
      jsonFormat.generate "sunbird-theme-settings.json" themeSettings;

  phoenixEquicordSettings =
    let
      schema = lib.trivial.importJSON ../../plugins/schema/phoenix.json;
      plugins = cfg.config.plugins.equicordPhoenix;
      pluginSettings =
        name: values:
        let
          plugin = schema.${name};
          keys = plugin.settings // {
            enable = "enabled";
          };
        in
        lib.attrsets.mapAttrsToList (
          key: lib.attrsets.nameValuePair "plugins.${plugin.upstreamName}.${keys.${key}}"
        ) values;
      typed = builtins.listToAttrs (
        lib.lists.concatLists (lib.attrsets.mapAttrsToList pluginSettings plugins)
      );
      values = typed // cfg.discord.phoenix.equicord.settings;
    in
    if values == { } then null else jsonFormat.generate "equicord-phoenix-settings.json" values;

  files = goofcord.files // {
    moonlightSettings = import ./moonlight.nix { inherit cfg lib pkgs; };
    inherit
      phoenixEquicordSettings
      settings
      themes
      quickCss
      dorionConfig
      legcordSettings
      legcordWeb
      sunbirdSettings
      sunbirdThemeSettings
      ;
  };

  activationScripts = lib.attrsets.optionalAttrs dorionNeedsActivation {
    setupDorionVencordSettings = import ../activation.nix {
      inherit lib pkgs;
      inherit (cfg) homeDirectory;
      dorionConfigDir = cfg.dorion.configDir;
      dorionClientType = dorionSettings.client_type;
      # Only search within one profile, including when extraSettings overrides it
      dorionProfile =
        let
          name = dorionSettings.profile;
        in
        if
          builtins.isString name
          && !builtins.elem name [
            ""
            "."
            ".."
          ]
          && !lib.strings.hasInfix "/" name
        then
          name
        else
          "default";
      dorionVencordSettings = baseConfigs.vencord;
    };
  };

  fileSpecs = mkFileSpecs {
    inherit
      cfg
      files
      isQuickCssUsed
      ;
  };

  fileCopyCommand = installFile pkgs;
  systemActivationScripts =
    activationScripts
    // lib.attrsets.optionalAttrs (fileSpecs != [ ]) {
      writeDiscordClientFiles = ''
        set -o errexit
        ${lib.strings.concatMapStringsSep "\n" fileCopyCommand fileSpecs}
      '';
    };
in
{
  inherit
    packages
    configs
    files
    mkVencordCfg
    pluginKit
    activationScripts
    systemActivationScripts
    fileSpecs
    fileCopyCommand
    ;
}
