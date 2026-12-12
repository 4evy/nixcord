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

  mod =
    if withVencord then
      {
        patcher = "${vencord}/patcher.js";
        dataDirEnv = "VENCORD_USER_DATA_DIR";
        dataDirSuffix = "/Library/Application Support/Vencord";
      }
    else if withEquicord then
      {
        patcher = "${equicord}/desktop/patcher.js";
        dataDirEnv = "EQUICORD_USER_DATA_DIR";
        dataDirSuffix = "/Library/Application Support/Equicord";
      }
    else
      null;

  sourceSet = callPackage ./sources { inherit branch withKrisp source; };
  inherit (sourceSet)
    moduleSrcs
    moduleVersions
    krispSrc
    ;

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
  !(withVencord && withEquicord)
) "Discord: Vencord and Equicord cannot both be enabled";
assert lib.asserts.assertMsg (
  !withVencord || vencord != null
) "Discord: withVencord requires a vencord package";
assert lib.asserts.assertMsg (
  !withEquicord || equicord != null
) "Discord: withEquicord requires an equicord package";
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
    inherit (finalAttrs) version;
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

    krispRuntimePath =
      if stdenv.hostPlatform.isLinux then
        "require('path').join(process.env.DISCORD_USER_DATA_DIR || process.env.XDG_CONFIG_HOME || require('path').join(require('os').homedir(), '.config'), '${configDirName}', '${version}', 'modules', 'discord_krisp')"
      else
        "require('path').join(process.env.DISCORD_USER_DATA_DIR || require('path').join(require('os').userInfo().homedir, 'Library', 'Application Support'), '${configDirName}', '${version}', 'modules', 'discord_krisp')";

    platformAttrs =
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
        )
        finalAttrs;
  in
  platformAttrs
  // {
    inherit pname meta;
    inherit (sourceSet) version;
    src = fetchurl { inherit (sourceSet.source.distro) url hash; };
    dontUnpack = true;
    stageModules = lib.getExe (
      callPackage ./modules {
        inherit version configDirName;
        stagedModuleVersions = moduleVersions;
      }
    );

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
