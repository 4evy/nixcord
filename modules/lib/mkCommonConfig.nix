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

  inherit (import ./. { inherit lib; })
    applyPostPatch
    mkBrowserBuild
    hasNonDefaultDefinition
    mkIsQuickCssUsed
    mkPluginKit
    mkDorionConfigAttrs
    mkSettingsFiles
    mkThemeFile
    mkConfigDirs
    mkAllFullConfigs
    mkInstalledPackages
    mkFileSpecs
    mkCopyCommands
    ;

  inherit (cfg) parseRules;

  normalizeModConfig = lib.attrsets.genAttrs [ "vencord" "equicord" ] (
    client: (import ./normalization/normalization.nix { inherit lib parseRules client; }).mkVencordCfg
  );
  mkVencordCfg = normalizeModConfig.vencord;
  inherit (pkgs.callPackage ./packages/packages.nix { inherit lib; }) mkFinalPackages;

  pluginKit = mkPluginKit {
    inherit cfg mkVencordCfg;
    configOptions = options.programs.nixcord.config;
  };

  fullConfigs = mkAllFullConfigs cfg pluginKit;

  inherit (fullConfigs)
    vencordFullConfig
    equicordFullConfig
    vesktopFullConfig
    equibopFullConfig
    goofcordFullConfig
    ;

  # Stock desktop builds already include the manifest. Browser builds
  # replace installPhase and still need the post-install hook
  desktopMod =
    pkg:
    if cfg.userPlugins == { } && (pkg.passthru.installsPackageJson or false) then
      pkg
    else
      applyPostPatch { inherit cfg pkg; };
  vencord = desktopMod cfg.discord.vencord.package;
  equicord = desktopMod cfg.discord.equicord.package;

  isQuickCssUsed = mkIsQuickCssUsed cfg;

  jsonFormat = pkgs.formats.json { };

  quickCss = pkgs.writeText "quickcss.css" cfg.quickCss;

  settings = mkSettingsFiles {
    inherit
      pkgs
      cfg
      normalizeModConfig
      vencordFullConfig
      equicordFullConfig
      vesktopFullConfig
      equibopFullConfig
      ;
  };

  themes = lib.attrsets.mapAttrs (mkThemeFile { inherit pkgs; }) cfg.config.themes;

  dorionSettings = mkDorionConfigAttrs cfg;
  dorionVencord =
    cfg.dorion.enable
    && builtins.isList dorionSettings.client_mods
    && builtins.elem "Vencord" dorionSettings.client_mods;
  patchDorion = dorionVencord && cfg.dorion.package ? cargoDeps && cfg.dorion.package ? overrideAttrs;
  # Separately installed and prebuilt clients still need the WebKit fallback
  dorionNeedsActivation = dorionVencord && (!cfg.dorion.installPackage || !patchDorion);
  dorionAttrs =
    dorionSettings
    // lib.optionalAttrs patchDorion {
      nixcord_vencord_settings = mkVencordCfg (
        pluginKit.mkFullConfig {
          client = "vencord";
          inherit (cfg) extraConfig;
        }
      );
    };

  dorionConfig =
    if cfg.dorion.enable then
      jsonFormat.generate "dorion-config${lib.optionalString patchDorion "-with-VencordSettings"}.json" dorionAttrs
    else
      null;

  legcordWeb = lib.attrsets.genAttrs [ "vencord" "equicord" ] (
    client:
    if cfg.legcord.enable && cfg.legcord.${client}.enable then
      import ./legcord.nix { inherit lib pkgs; } {
        inherit client themes;
        browserBuild = mkBrowserBuild { inherit cfg client; };
        settings = normalizeModConfig.${client} (
          pluginKit.mkFullConfig {
            inherit client;
            inherit (cfg) extraConfig;
          }
        );
        quickCss = if hasNonDefaultDefinition options.programs.nixcord.quickCss then cfg.quickCss else null;
      }
    else
      null
  );

  # Bundled Legcord mods must use the Nix-built files and skip bundle updates
  legcordAttrs =
    let
      inherit (cfg) legcord;
      bundledMods =
        lib.lists.optional legcord.vencord.enable "vencord"
        ++ lib.lists.optional legcord.equicord.enable "equicord";
      autoSettings = lib.attrsets.optionalAttrs (bundledMods != [ ]) (
        lib.attrsets.genAttrs [ "mods" "noBundleUpdates" ] (
          name: lib.lists.unique ((legcord.settings.${name} or [ ]) ++ bundledMods)
        )
      );
    in
    legcord.settings // autoSettings // { doneSetup = true; };

  legcordSettings =
    if cfg.legcord.enable then jsonFormat.generate "legcord-config.json" legcordAttrs else null;

  goofcordCanUseSystemMod = cfg.goofcord.enable && cfg.goofcord.package != null;

  goofcordBrowserBuild =
    if goofcordCanUseSystemMod then
      mkBrowserBuild {
        inherit cfg;
        client = cfg.goofcord.clientMod;
      }
    else
      null;

  goofcordModSettings = builtins.toJSON (
    normalizeModConfig.${cfg.goofcord.clientMod} goofcordFullConfig
  );

  goofcordSettingsBootstrapText = ''
    ;localStorage.setItem(
      ${
        builtins.toJSON (
          if cfg.goofcord.clientMod == "vencord" then "VencordSettings" else "EquicordSettings"
        )
      },
      ${builtins.toJSON goofcordModSettings}
    );
  '';

  goofcordSettingsBootstrap = pkgs.writeText "goofcord-settings-bootstrap.js" goofcordSettingsBootstrapText;

  enabledGoofcordThemePaths = lib.trivial.pipe (goofcordFullConfig.enabledThemes or [ ]) [
    (map (lib.strings.removeSuffix ".css"))
    (lib.lists.filter (name: builtins.hasAttr name themes))
    (map (name: themes.${name}))
  ];

  goofcordThemeSeparator = pkgs.writeText "goofcord-theme-separator" "\n";

  goofcordThemes =
    if enabledGoofcordThemePaths == [ ] then
      pkgs.writeText "goofcord-themes.css" ""
    else
      pkgs.concatText "goofcord-themes.css" (
        lib.strings.intersperse goofcordThemeSeparator enabledGoofcordThemePaths
      );

  goofcordQuickCss =
    if isQuickCssUsed cfg.goofcordConfig then quickCss else pkgs.writeText "goofcord-quickcss.css" "";

  finalPackages = mkFinalPackages {
    inherit sunbirdRuntime patchDorion;
    inherit
      cfg
      vencord
      equicord
      goofcordBrowserBuild
      goofcordSettingsBootstrap
      goofcordQuickCss
      goofcordThemes
      ;
  };

  goofcordSupport =
    if goofcordCanUseSystemMod then "${finalPackages.goofcord}/share/goofcord" else null;

  goofcordManagedAssetFiles = [
    "PreVencord.js"
    "PostVencord.js"
    "ClientMod.js"
    "ClientModStyles.css"
    "QuickCSS.css"
    "Themes.css"
  ];

  # Track previous names so GoofCord removes old copies before loading assets
  goofcordManagedFiles =
    goofcordManagedAssetFiles
    ++ map (name: "Nixcord${name}") goofcordManagedAssetFiles
    ++ [
      "Vencord.js"
      "VencordStyles.css"
      "Equicord.js"
      "EquicordStyles.css"
    ];

  goofcordSettingsAssets =
    if builtins.isAttrs (cfg.goofcord.settings.assets or { }) then
      cfg.goofcord.settings.assets or { }
    else
      { };

  goofcordAttrs =
    cfg.goofcord.settings
    // lib.attrsets.optionalAttrs cfg.goofcord.autoscroll.enable { autoscroll = true; }
    // {
      assets =
        goofcordSettingsAssets
        // cfg.goofcord.extraAssets
        // lib.attrsets.optionalAttrs (goofcordSupport != null) {
          PreVencord = "${goofcordSupport}/preVencord.js";
          PostVencord = "${goofcordSupport}/postVencord.js";
          ClientMod = "${goofcordSupport}/clientMod.js";
          ClientModStyles = "${goofcordSupport}/clientMod.css";
          QuickCSS = "${goofcordSupport}/quickCss.css";
          Themes = "${goofcordSupport}/themes.css";
        };
      managedFiles = goofcordManagedFiles;
    };

  goofcordSettings =
    if goofcordSupport != null then
      jsonFormat.generate "goofcord-settings.json" goofcordAttrs
    else
      null;

  packages = {
    inherit vencord equicord;
    final = finalPackages;
    installed = mkInstalledPackages cfg finalPackages;
  };

  configs = fullConfigs // {
    inherit
      dorionAttrs
      legcordAttrs
      goofcordAttrs
      goofcordModSettings
      goofcordSettingsBootstrapText
      ;
  };

  inherit (cfg.discord.phoenix) sunbird;
  sunbirdRuntime =
    let
      catalog = (lib.importJSON ../../pkgs/sunbird/plugin-catalog.json).plugins;
      bundles = pkgs.callPackage ../../pkgs/sunbird/plugin-catalog.nix { };
      plugins =
        lib.mapAttrs
          (
            name: _:
            if catalog ? ${name} then
              "${bundles}/plugins/${name}.${catalog.${name}.format}"
            else
              throw "Unknown Sunbird plugin '${name}': use a catalog ID or provide a bundle in discord.phoenix.sunbird.userPlugins"
          )
          (
            lib.filterAttrs (
              name: plugin: plugin.enable == true && !(sunbird.userPlugins ? ${name})
            ) sunbird.config.plugins
          )
        // sunbird.userPlugins;
    in
    if plugins == { } then
      sunbird.package
    else
      pkgs.callPackage ../../pkgs/sunbird/with-plugins.nix {
        inherit plugins;
        sunbird = sunbird.package;
      };

  sunbirdSettings =
    let
      plugins = sunbird.config.plugins;
      namesWith = value: builtins.attrNames (lib.filterAttrs (_: plugin: plugin.enable == value) plugins);
      settings = lib.filterAttrs (_: prefs: prefs != { }) (
        lib.mapAttrs (_: plugin: removeAttrs plugin [ "enable" ]) plugins
      );
      enabled = namesWith true;
      disabled = namesWith false;
    in
    if enabled == [ ] && disabled == [ ] && settings == { } then
      null
    else
      jsonFormat.generate "sunbird-plugins.json" { inherit enabled disabled settings; };

  files = {
    inherit
      settings
      themes
      quickCss
      dorionConfig
      legcordSettings
      legcordWeb
      goofcordSettings
      goofcordSupport
      sunbirdSettings
      goofcordQuickCss
      goofcordThemes
      ;
  };

  mkActivationScripts =
    wrapScript:
    import ./activation.nix {
      inherit
        lib
        pkgs
        mkVencordCfg
        wrapScript
        ;
      cfg = cfg // {
        config = pluginKit.configuredConfig;
      };
    };

  fileSpecs = mkFileSpecs {
    inherit
      cfg
      files
      isQuickCssUsed
      ;
  };

  fileCopyCommands = command: mkCopyCommands { inherit fileSpecs command; };

  mkUserConfig =
    {
      user,
      homeDirectory,
      xdgConfigHome,
      xdgDataHome,
    }:
    let
      basePath =
        if pkgs.stdenvNoCC.hostPlatform.isDarwin then
          "${cfg.homeDirectory}/Library/Application Support"
        else
          cfg.xdgConfigHome;
    in
    lib.modules.mkMerge [
      (mkConfigDirs cfg basePath)
      {
        user = lib.modules.mkDefault user;
        homeDirectory = lib.modules.mkDefault homeDirectory;
        xdgConfigHome = lib.modules.mkDefault xdgConfigHome;
        finalPackage = packages.final;
        discord.phoenix.configDir = lib.modules.mkIf pkgs.stdenv.hostPlatform.isLinux (
          lib.modules.mkDefault "${xdgDataHome}/discord-phoenix"
        );
      }
    ];
in
{
  inherit
    cfg
    packages
    configs
    files
    mkVencordCfg
    isQuickCssUsed
    mkConfigDirs
    mkUserConfig
    dorionNeedsActivation
    mkActivationScripts
    fileSpecs
    fileCopyCommands
    ;
}
