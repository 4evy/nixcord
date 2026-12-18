{
  stdenv,
  fetchurl,
  brotli,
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
  withMoonlight ? false,
  moonlight ? null,
  withOpenASAR ? false,
  openasar ? null,
  # Darwin requires argument lists, while Linux also accepts shell flags
  commandLineArgs ? [ ],
  withKrisp ? false,
  withDispatch ? !stdenv.hostPlatform.isLinux,
  dispatchOpenSSL ? null,
  withNdi ? true,
  withTTS ? true,
  enableAutoscroll ? false,
  # Darwin base directory; Discord appends its branch name
  # Null resolves at launch to $HOME/Library/Application Support/nixcord
  appDataDir ? null,
  modDataDir ? null,
}:
let
  inherit (stdenv.hostPlatform) isLinux isDarwin;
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
        patcher = "${vencord}/${vencord.patcherPath or "patcher.js"}";
        dataDirEnv = "VENCORD_USER_DATA_DIR";
        dataDirSuffix = "/Library/Application Support/Vencord";
      }
    else if withEquicord then
      {
        patcher = "${equicord}/${equicord.patcherPath or "desktop/patcher.js"}";
        dataDirEnv = "EQUICORD_USER_DATA_DIR";
        dataDirSuffix = "/Library/Application Support/Equicord";
      }
    else if withMoonlight then
      {
        patcher = "${moonlight}/injector.js";
        # Moonlight takes the original host explicitly. Nix owns updates
        invoke = ''.inject(require("node:path").join(__dirname, "../_app.asar"), { disablePersist: true })'';
      }
    else
      null;

  sourceSet = callPackage ./sources {
    inherit
      branch
      withKrisp
      withDispatch
      withNdi
      source
      fetchurl
      ;
  };
  inherit (sourceSet) moduleSrcs moduleVersions;
  hasKrispModule = moduleSrcs ? discord_krisp;
  # The installer copies the separately prepared Krisp module
  unpackedModules = builtins.removeAttrs moduleSrcs [ "discord_krisp" ];
  hostDir = if isLinux then layout.appDir else builtins.dirOf layout.appDir;
  patchTools = callPackage ./patching { };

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
  !withMoonlight || !(withVencord || withEquicord)
) "Discord: Moonlight cannot be combined with Vencord or Equicord";
assert lib.asserts.assertMsg (
  !withMoonlight || moonlight != null
) "Discord: withMoonlight requires a moonlight package";
assert lib.asserts.assertMsg (
  !withVencord || vencord != null
) "Discord: withVencord requires a vencord package";
assert lib.asserts.assertMsg (
  !withEquicord || equicord != null
) "Discord: withEquicord requires an equicord package";
assert lib.asserts.assertMsg (
  !isDarwin || (builtins.isList commandLineArgs && builtins.all builtins.isString commandLineArgs)
) "Discord: commandLineArgs must be a list of strings on Darwin";
assert lib.asserts.assertMsg (
  appDataDir == null || (isDarwin && lib.strings.hasPrefix "/" appDataDir)
) "Discord: appDataDir must be an absolute Darwin path";
assert lib.asserts.assertMsg (
  modDataDir == null || (isDarwin && lib.strings.hasPrefix "/" modDataDir)
) "Discord: modDataDir must be an absolute Darwin path";
assert lib.asserts.assertMsg (
  !withOpenASAR || openasar != null
) "Discord: OpenASAR requires an openasar package for updater and data directory patching";
assert lib.asserts.assertMsg (
  !isLinux || !(moduleSrcs ? discord_dispatch) || dispatchOpenSSL != null
) "Discord: Linux Dispatch requires an explicit dispatchOpenSSL package providing OpenSSL 1.1";
stdenv.mkDerivation (
  finalAttrs:
  let
    inherit (finalAttrs) version;
    krispModule = callPackage ./krisp {
      krispSrc = moduleSrcs.discord_krisp;
      patchKrispIndex = patchTools.krisp.index;
    };
    krispDataDir =
      if isLinux then
        "process.env.XDG_CONFIG_HOME || require('path').join(require('os').homedir(), '.config')"
      else
        "require('path').join(require('os').userInfo().homedir, 'Library', 'Application Support')";

    platformArgs = {
      inherit
        binaryName
        layout
        moduleSrcs
        commandLineArgs
        ;
    };
    platform =
      if isLinux then
        callPackage ./platforms/linux (
          platformArgs
          // {
            inherit
              desktopName
              withTTS
              enableAutoscroll
              dispatchOpenSSL
              ;
          }
        )
      else
        callPackage ./platforms/darwin (platformArgs // { inherit appDataDir modDataDir mod; });
    platformAttrs = platform finalAttrs;
  in
  platformAttrs
  // {
    inherit pname meta;
    inherit (sourceSet) version src;
    nativeBuildInputs = [ brotli ] ++ platformAttrs.nativeBuildInputs;
    dontUnpack = true;
    stageModules = lib.meta.getExe (
      callPackage ./modules {
        inherit version configDirName;
        stagedModuleVersions = moduleVersions;
      }
    );

    installPhase = ''
      runHook preInstall

      # Both host and module archives have a single files/ prefix
      extractDistro() {
        mkdir --parents "$2"
        brotli --decompress < "$1" | tar --extract --file=- --strip-components=1 --directory="$2"
      }

      extractDistro "$src" "$out/${hostDir}"
      ${lib.strings.concatMapAttrsStringSep "\n" (name: src: ''
        extractDistro ${src} "$out/${layout.modulesDir}/${name}"
      '') unpackedModules}

      ${lib.strings.optionalString isDarwin ''
        # The host archive includes a separate launcher bundle with mode-000 links
        find "$out/${hostDir}" -type l -exec chmod --no-dereference 777 {} +
      ''}

      mkdir --parents "$out/bin"
      ln --symbolic "$out/${layout.executable}" "$out/bin/${binaryName}"

      runHook postInstall
    '';

    postInstall =
      callPackage ./install.nix {
        inherit
          mod
          withOpenASAR
          hasKrispModule
          krispModule
          ;
        patchStockUpdater = patchTools.updater;
        patchLauncher = patchTools.launcher;
        patchVoiceKrisp = patchTools.krisp.voice;
        krispRuntimePath = "require('path').join(process.env.DISCORD_USER_DATA_DIR || ${krispDataDir}, '${configDirName}', '${version}', 'modules', 'discord_krisp')";
        launcherPath = "$out/${layout.executable}";
        openasar = patchedOpenasar;
        resourcesDir = "$out/${layout.resourcesDir}";
        modulesDir = "$out/${layout.modulesDir}";
      }
      + platformAttrs.postInstall;

    passthru = {
      inherit (sourceSet) source;
      inherit
        branch
        binaryName
        desktopName
        configDirName
        moduleSrcs
        moduleVersions
        ;
      inherit (finalAttrs) stageModules;
      updateScript = lib.meta.getExe (callPackage ./sources/update { inherit branch; });
      tests = import ./tests { inherit lib stdenv callPackage; };
      commandLineArgsAsList = true;
      managesUpdates = true;
      krispPatched = hasKrispModule;
    }
    // lib.attrsets.optionalAttrs hasKrispModule {
      inherit krispModule;
    };
  }
)
