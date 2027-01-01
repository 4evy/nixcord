{
  lib,
  stdenvNoCC,
  buildFHSEnv,
  fetchurl,
  fetchFromGitHub,
  callPackage,
  sunbird ? null,
  equicordPhoenix ? null,
  channel ? null,
  source ? null,
  patcher ? fetchFromGitHub (lib.trivial.importJSON ./patcher.json),
  expiryPatcher ? (callPackage ../../sunbird { }).expiryPatcher,
  payload ? null,
  unwrapped ? null,
  linuxRuntime ? import ./linux/runtime.nix { withSunbird = sunbird != null; },
  withPatches ? false,
  commandLineArgs ? [ ],
  # Linux compatibility mode for software expecting conventional library paths
  useFHSEnv ? false,
}@args:
let
  inherit (stdenvNoCC.hostPlatform)
    isAarch64
    isDarwin
    isLinux
    system
    ;
  withSunbird = sunbird != null;
  withRuntime = withSunbird || equicordPhoenix != null;
  runtimeName = if withSunbird then "Sunbird" else "Equicord";
  runtime = if withSunbird then sunbird else equicordPhoenix;
  runtimeLibrary =
    if !withRuntime then
      null
    else
      let
        library = if withSunbird then "libphoenix" else "libequicord";
        path = runtime.libraryPath or "lib/${library}${stdenvNoCC.hostPlatform.extensions.sharedLibrary}";
      in
      "${runtime}/${path}";
  patchHost = withPatches && !withSunbird;
  host = import ./sources.nix {
    inherit
      lib
      system
      patchHost
      sunbird
      runtime
      channel
      source
      ;
  };
  inherit (host) platforms;
  mkPackage = if useFHSEnv then buildFHSEnv else stdenvNoCC.mkDerivation;
  wrapperArgs = lib.trivial.pipe commandLineArgs [
    (lib.lists.concatMap (arg: [
      "--add-flag"
      arg
    ]))
    lib.strings.escapeShellArgs
  ];
  platform = callPackage (if isDarwin then ./darwin else ./linux) (
    {
      inherit wrapperArgs;
    }
    // lib.attrsets.optionalAttrs isLinux {
      inherit
        commandLineArgs
        runtimeLibrary
        withSunbird
        useFHSEnv
        ;
      runtimeFor = linuxRuntime;
    }
  );
  withArgs =
    {
      drop ? [ ],
      extra ? { },
    }:
    callPackage ./. (builtins.removeAttrs args drop // extra);
in
assert lib.asserts.assertMsg (
  !withSunbird || equicordPhoenix == null
) "discord-phoenix: Sunbird and Equicord cannot be loaded together";
assert lib.asserts.assertMsg (!useFHSEnv || isLinux) "discord-phoenix: useFHSEnv is Linux-only";
assert lib.asserts.assertMsg (
  builtins.isList commandLineArgs && builtins.all builtins.isString commandLineArgs
) "discord-phoenix: commandLineArgs must be a list of strings";
mkPackage (
  finalAttrs:
  let
    platformAttrs = platform finalAttrs;
  in
  platformAttrs
  // {
    pname = "discord-phoenix";
    inherit (finalAttrs.passthru.source) version;
    meta = {
      description =
        "Discord's native Phoenix desktop client"
        + lib.strings.optionalString withRuntime " with the ${runtimeName} plugin runtime"
        + lib.strings.optionalString patchHost " (patched)";
      longDescription =
        if !withRuntime && !patchHost then
          "Uses Discord's original account eligibility and build expiry checks."
        else
          lib.strings.optionalString withRuntime ''
            Loads ${runtimeName} from the Nix store.
          ''
          + lib.strings.optionalString patchHost ''
            The host is patched to skip account eligibility and build expiry checks.
          '';
      homepage = "https://discord.com/";
      license = lib.licenses.unfree;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      mainProgram = finalAttrs.pname;
      platforms = if useFHSEnv then lib.lists.intersectLists lib.platforms.linux platforms else platforms;
      maintainers = [ lib.maintainers._4evy ];
    };
    passthru =
      platformAttrs.passthru
      // {
        inherit (host) selectedChannel source;
        src = fetchurl {
          inherit (finalAttrs.passthru.source) url hash;
          name = "${finalAttrs.pname}-${finalAttrs.version}-${system}.distro";
        };
        inherit
          runtime
          runtimeLibrary
          patchHost
          patcher
          expiryPatcher
          ;
        # Keep launcher options out of the expensive binary preparation
        payload = lib.trivial.defaultTo (callPackage
          (if isDarwin then ./darwin/bundle.nix else ./linux/payload.nix)
          (
            {
              inherit (finalAttrs) version;
              meta = finalAttrs.meta // {
                mainProgram = "discord-phoenix";
              };
              inherit (finalAttrs.passthru)
                src
                patchHost
                patcher
                expiryPatcher
                ;
            }
            // lib.attrsets.optionalAttrs isDarwin { inherit runtimeLibrary withSunbird; }
          )
        ) payload;
        unwrapped = lib.trivial.defaultTo platformAttrs.passthru.unwrapped unwrapped;
        channels =
          lib.attrsets.genAttrs
            [
              "canary"
              "development"
              "ptb"
              "stable"
            ]
            (
              channel:
              withArgs {
                drop = [
                  "source"
                  "payload"
                  "unwrapped"
                ];
                extra = { inherit channel; };
              }
            );
        patched = withArgs {
          drop = [
            "source"
            "payload"
            "unwrapped"
          ];
          extra = {
            withPatches = true;
          };
        };
        tests = {
          desktop = callPackage ./tests/desktop.nix { package = finalAttrs.finalPackage; };
        }
        // lib.attrsets.optionalAttrs isLinux (
          {
            launch =
              let
                test = callPackage ./tests/launch.nix { package = finalAttrs.finalPackage; };
              in
              if isAarch64 then
                test.extend {
                  modules = [
                    {
                      # Hosted ARM Linux runners use software emulation
                      requiredFeatures.kvm = false;
                      nodes.machine.virtualisation.cores = 2;
                      # Keep guest boot time out of the window assertion's deadline
                      testScript = lib.modules.mkBefore "machine.connect()";
                    }
                  ];
                }
              else
                test;
          }
          // lib.attrsets.optionalAttrs (!useFHSEnv) {
            fhs-launch =
              (withArgs {
                drop = [ "unwrapped" ];
                extra = {
                  useFHSEnv = true;
                };
              }).tests.launch;
          }
        );
      }
      // lib.attrsets.optionalAttrs (source == null && channel == null && !withRuntime) {
        updateScript = lib.meta.getExe (
          callPackage (if patchHost then ./update/patched.nix else ./update/stock.nix) { }
        );
      };
  }
)
