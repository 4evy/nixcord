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
  withPatches ? false,
  commandLineArgs ? [ ],
  # Linux compatibility mode for software expecting conventional library paths
  useFHSEnv ? false,
}:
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
  runtimeLibrary =
    if withSunbird then
      "${sunbird}/lib/libphoenix${stdenvNoCC.hostPlatform.extensions.sharedLibrary}"
    else if equicordPhoenix != null then
      "${equicordPhoenix}/lib/libequicord${stdenvNoCC.hostPlatform.extensions.sharedLibrary}"
    else
      null;
  patchStandalone = withPatches && !withRuntime;
  sources = lib.trivial.importJSON (
    if patchStandalone then ./patched-sources.json else ./sources.json
  );
  useSunbirdSource = withSunbird && sunbird ? phoenixSource;
  selectedChannel =
    if useSunbirdSource then
      let
        # Sunbird pins its own host independently of the requested channel
        match = builtins.match "https://[^/]+/distro/phoenix/([^/]+)/.*" sunbird.phoenixSource.url;
      in
      if match == null then null else builtins.head match
    else
      lib.trivial.defaultTo (if sources ? "${system}-canary" then "canary" else "development") channel;
  sourceSystems =
    release:
    lib.trivial.pipe sources [
      builtins.attrNames
      (builtins.filter (lib.strings.hasSuffix "-${release}"))
      (map (lib.strings.removeSuffix "-${release}"))
    ];
  hostPlatforms =
    if useSunbirdSource then
      sunbird.meta.platforms
    else if channel == null then
      lib.lists.unique (sourceSystems "canary" ++ sourceSystems "development")
    else
      sourceSystems channel;
  platforms =
    if equicordPhoenix != null then
      lib.lists.intersectLists hostPlatforms (equicordPhoenix.meta.platforms or hostPlatforms)
    else
      hostPlatforms;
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
    }
  );
  withArgs =
    extraArgs:
    callPackage ./. (
      {
        inherit
          sunbird
          equicordPhoenix
          channel
          withPatches
          commandLineArgs
          useFHSEnv
          ;
      }
      // extraArgs
    );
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
    src = fetchurl {
      inherit (finalAttrs.passthru.source) url hash;
      name = "${finalAttrs.pname}-${finalAttrs.version}-${system}.distro";
    };
    meta = {
      description =
        if patchStandalone then
          "Discord's native Phoenix desktop client with its account access gate patched"
        else if withRuntime then
          "Discord's native Phoenix desktop client with the ${runtimeName} plugin runtime"
        else
          "Discord's native Phoenix desktop client";
      longDescription =
        if patchStandalone then
          ''
            The host is patched so every account access gate evaluator returns true
            instead of checking the account's Phoenix experiments.
          ''
        else if withRuntime then
          "Loads ${runtimeName} from the Nix store."
        else
          "Uses Discord's original account eligibility and build expiry checks.";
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
        # Keep launcher options out of the expensive binary preparation
        payload = callPackage (if isDarwin then ./darwin/bundle.nix else ./linux/payload.nix) (
          {
            inherit (finalAttrs) src version;
            meta = finalAttrs.meta // {
              mainProgram = "discord-phoenix";
            };
            inherit patchStandalone;
            patcher = fetchFromGitHub (lib.trivial.importJSON ./patcher.json);
            inherit (callPackage ../../sunbird { }) expiryPatcher;
          }
          // lib.attrsets.optionalAttrs isDarwin { inherit runtimeLibrary withSunbird; }
        );
        inherit selectedChannel;
        source =
          if useSunbirdSource then
            sunbird.phoenixSource
          else
            sources."${system}-${selectedChannel}"
              or (throw "Discord Phoenix ${selectedChannel} is unavailable on ${system}");
        channels = lib.attrsets.genAttrs [
          "canary"
          "development"
          "ptb"
          "stable"
        ] (channel: withArgs { inherit channel; });
        patched = withArgs { withPatches = true; };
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
            fhs-launch = (withArgs { useFHSEnv = true; }).tests.launch;
          }
        );
      }
      // lib.attrsets.optionalAttrs (channel == null && !withRuntime) {
        updateScript = lib.meta.getExe (
          callPackage (if patchStandalone then ./update/patched.nix else ./update/stock.nix) { }
        );
      };
  }
)
