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

  phoenix = import ./phoenix.nix { inherit cfg lib pkgs; };

  finalPackages = mkFinalPackages {
    inherit
      cfg
      vencord
      equicord
      patchDorion
      ;
    inherit (phoenix) sunbirdRuntime;
    goofcord = goofcord.package;
  };

  packages = {
    inherit vencord equicord;
    final = finalPackages;
    installed = mkInstalledPackages cfg finalPackages;
  };

  configs = fullConfigs // goofcord.configs // { inherit dorionAttrs legcordAttrs; };

  files =
    goofcord.files
    // phoenix.files
    // {
      moonlightSettings = import ./moonlight.nix { inherit cfg lib pkgs; };
      inherit
        settings
        themes
        quickCss
        dorionConfig
        legcordSettings
        legcordWeb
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
