{
  stdenv,
  fetchurl,
  lib,
  callPackage,

  # Options
  branch ? "stable",
  # Override the complete host and module source record together
  source ? null,
  withVencord ? false,
  vencord ? null,
  withEquicord ? false,
  equicord ? null,
  withOpenASAR ? false,
  openasar ? null,
  # Darwin requires argument lists, while Linux also accepts shell flags
  commandLineArgs ? [ ],
  withKrisp ? false,
  withTTS ? true,
  enableAutoscroll ? false,
  # Darwin base directory; Discord appends its branch name
  # Null resolves at launch to $HOME/Library/Application Support/nixcord
  appDataDir ? null,
  modDataDir ? null,
}:
let
  metadata = callPackage ./metadata.nix { inherit branch; };
  inherit (metadata)
    pname
    meta
    binaryName
    desktopName
    configDirName
    layout
    ;

  mods = {
    vencord = {
      enabled = withVencord;
      patcher = "${vencord}/patcher.js";
      dataDirEnv = "VENCORD_USER_DATA_DIR";
      dataDirSuffix = "/Library/Application Support/Vencord";
    };
    equicord = {
      enabled = withEquicord;
      patcher = "${equicord}/desktop/patcher.js";
      dataDirEnv = "EQUICORD_USER_DATA_DIR";
      dataDirSuffix = "/Library/Application Support/Equicord";
    };
  };
  enabledMods = lib.filter (mod: mod.enabled) (builtins.attrValues mods);
  mod = if enabledMods == [ ] then null else builtins.head enabledMods;

  sourceSet = callPackage ./sources { inherit branch withKrisp source; };
  inherit (sourceSet)
    version
    moduleSrcs
    moduleVersions
    krispSrc
    ;

  krisp = callPackage ./krisp {
    inherit
      withKrisp
      version
      configDirName
      krispSrc
      ;
  };
  inherit (krisp) krispModule deployKrisp patchVoiceKrisp;
  hasKrispModule = withKrisp && krispModule != null;
  hasDeployKrisp = withKrisp && deployKrisp != null;

  stageModules = callPackage ./modules {
    inherit version configDirName;
    stagedModuleVersions = moduleVersions;
  };

  krispRuntimePath =
    if stdenv.hostPlatform.isLinux then
      "require('path').join(process.env.DISCORD_USER_DATA_DIR || process.env.XDG_CONFIG_HOME || require('path').join(require('os').homedir(), '.config'), '${configDirName}', '${version}', 'modules', 'discord_krisp')"
    else
      "require('path').join(process.env.DISCORD_USER_DATA_DIR || require('path').join(require('os').userInfo().homedir, 'Library', 'Application Support'), '${configDirName}', '${version}', 'modules', 'discord_krisp')";

  patchedOpenasar = openasar.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./patching/openasar.patch ];
    # Older nixpkgs releases still need these fixes. Let nixpkgs apply them first
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/cmdSwitches.js \
        --replace-quiet 'libopenh264-2.5.1-linux64.7.so' 'libopenh264-2.7.0-linux64.8.so' \
        --replace-quiet 'EnableDrDc,' ""
    '';
  });
in
assert lib.asserts.assertMsg (lib.meta.availableOn stdenv.hostPlatform {
  inherit meta;
}) "Discord: unsupported platform '${stdenv.hostPlatform.system}'";
assert lib.asserts.assertMsg (
  builtins.length enabledMods <= 1
) "Discord: Vencord and Equicord cannot both be enabled";
assert lib.asserts.assertMsg (
  !stdenv.hostPlatform.isDarwin
  || (builtins.isList commandLineArgs && builtins.all builtins.isString commandLineArgs)
) "Discord: commandLineArgs must be a list of strings on Darwin";
assert lib.asserts.assertMsg (
  appDataDir == null || (stdenv.hostPlatform.isDarwin && lib.strings.hasPrefix "/" appDataDir)
) "Discord: appDataDir must be an absolute Darwin path";
assert lib.asserts.assertMsg (
  modDataDir == null || (stdenv.hostPlatform.isDarwin && lib.strings.hasPrefix "/" modDataDir)
) "Discord: modDataDir must be an absolute Darwin path";
assert lib.asserts.assertMsg (
  !withOpenASAR || openasar != null
) "Discord: OpenASAR requires an openasar package for updater and data directory patching";
stdenv.mkDerivation (
  finalAttrs:
  let
    platformBuilder =
      callPackage (if stdenv.hostPlatform.isLinux then ./platforms/linux else ./platforms/darwin)
        (
          {
            inherit
              binaryName
              layout
              commandLineArgs
              hasDeployKrisp
              deployKrisp
              ;
            # The installer copies the separately prepared Krisp module
            moduleSrcs = builtins.removeAttrs moduleSrcs [ "discord_krisp" ];
          }
          // (
            if stdenv.hostPlatform.isLinux then
              { inherit desktopName withTTS enableAutoscroll; }
            else
              { inherit appDataDir modDataDir mod; }
          )
        );
    platformAttrs = platformBuilder finalAttrs;
  in
  platformAttrs
  // {
    inherit pname version meta;
    src = fetchurl { inherit (sourceSet.source.distro) url hash; };
    dontUnpack = true;
    stageModules = lib.getExe stageModules;

    postInstall =
      callPackage ./install.nix {
        inherit
          mod
          withOpenASAR
          hasKrispModule
          krispModule
          patchVoiceKrisp
          krispRuntimePath
          ;
        patchStockUpdater = callPackage ./patching/updater { };
        patchLauncher = callPackage ./patching/launcher { };
        launcherPath = "$out/${layout.executable}";
        openasar = patchedOpenasar;
        resourcesDir = "$out/${layout.resourcesDir}";
        modulesDir = "$out/${layout.modulesDir}";
      }
      + (platformAttrs.postInstall or "");

    passthru = {
      inherit (sourceSet) source;
      inherit moduleSrcs moduleVersions;
      updateScript = lib.getExe (callPackage ./sources/update { inherit branch; });
      inherit (finalAttrs) stageModules;
      tests = import ./tests.nix { inherit lib stdenv callPackage; };
      commandLineArgsAsList = true;
      krispPatched = hasKrispModule;
    };
  }
)
