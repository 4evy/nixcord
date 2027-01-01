{
  stdenv,
  fetchurl,
  lib,
  callPackage,

  # Options
  branch ? "stable",
  # Override the complete host and module source record together
  source ? null,
  # Custom injection uses the same patcher record exposed by passthru.mod
  clientMod ? null,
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
  # Darwin appends the branch name to this base directory
  # Null resolves at launch to $HOME/Library/Application Support/nixcord
  appDataDir ? null,
  modDataDir ? null,
  # Prepared inputs can be shared by several launchers
  patchTools ? callPackage ./patching { },
  patchedOpenasar ?
    if openasar == null then
      null
    else
      openasar.patched or (callPackage ./patching/openasar { inherit openasar; }),
  krispModule ? null,
  moduleStager ? null,
  payload ? null,
}@args:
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

  mod = import ./mod.nix {
    inherit
      lib
      clientMod
      withVencord
      vencord
      withEquicord
      equicord
      withMoonlight
      moonlight
      ;
  };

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
in
assert lib.asserts.assertMsg (lib.meta.availableOn stdenv.hostPlatform {
  inherit meta;
}) "Discord: unsupported platform '${stdenv.hostPlatform.system}'";
assert lib.asserts.assertMsg (mod == null || mod ? patcher) "Discord: clientMod requires a patcher";
assert lib.asserts.assertMsg (
  mod == null || !(mod ? dataDirEnv) || (mod ? dataDirSuffix)
) "Discord: clientMod with dataDirEnv requires dataDirSuffix";
assert lib.asserts.assertMsg (
  !isLinux
  || builtins.isString commandLineArgs
  || (builtins.isList commandLineArgs && builtins.all builtins.isString commandLineArgs)
) "Discord: commandLineArgs must be a string or list of strings on Linux";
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
  !withOpenASAR || patchedOpenasar != null
) "Discord: OpenASAR requires an openasar package for updater and data directory patching";
assert lib.asserts.assertMsg (
  !isLinux || !(moduleSrcs ? discord_dispatch) || dispatchOpenSSL != null
) "Discord: Linux Dispatch requires an explicit dispatchOpenSSL package providing OpenSSL 1.1";
stdenv.mkDerivation (
  finalAttrs:
  let
    inherit (finalAttrs) version;
    stages = finalAttrs.passthru;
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
    inherit (sourceSet) version;
    dontUnpack = true;
    stageModules = lib.meta.getExe stages.moduleStager;

    installPhase = ''
      runHook preInstall
      ${callPackage ./install.nix {
        inherit mod withOpenASAR;
        inherit (stages) payload;
        launcherPath = "$out/${layout.executable}";
        openasar = stages.patchedOpenasar;
        resourcesDir = "$out/${layout.resourcesDir}";
      }}

      mkdir --parents "$out/bin"
      ln --symbolic "$out/${layout.executable}" "$out/bin/${binaryName}"
      runHook postInstall
    '';

    passthru =
      (platformAttrs.passthru or { })
      // {
        inherit (sourceSet) source src;
        inherit
          branch
          binaryName
          desktopName
          configDirName
          moduleSrcs
          moduleVersions
          layout
          patchTools
          patchedOpenasar
          mod
          ;
        inherit (finalAttrs) stageModules;
        moduleStager = lib.trivial.defaultTo (callPackage ./modules {
          inherit version configDirName;
          stagedModuleVersions = moduleVersions;
        }) moduleStager;
        payload = lib.trivial.defaultTo (callPackage ./payload.nix {
          inherit (finalAttrs)
            pname
            version
            meta
            ;
          inherit layout moduleSrcs withOpenASAR;
          inherit (stages) src patchTools;
          krispModule = stages.krispModule or null;
        }) payload;
        branches = lib.attrsets.mapAttrs (
          name: _:
          callPackage ./. (
            builtins.removeAttrs args [
              "source"
              "payload"
              "moduleStager"
              "krispModule"
            ]
            // {
              branch = name;
            }
          )
        ) (import ./common.nix { inherit lib; }).byBranch;
        updateScript = lib.meta.getExe (callPackage ./sources/update { inherit branch; });
        tests = import ./tests { inherit lib stdenv callPackage; };
        commandLineArgsAsList = true;
        krispPatched = hasKrispModule;
      }
      // lib.attrsets.optionalAttrs hasKrispModule {
        krispModule = lib.trivial.defaultTo (callPackage ./krisp {
          krispSrc = moduleSrcs.discord_krisp;
          patchKrispIndex = stages.patchTools.krisp.index;
        }) krispModule;
      };
  }
)
