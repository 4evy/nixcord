{
  lib,
  stdenvNoCC,
  buildFHSEnv,
  fetchurl,
  fetchFromGitHub,
  callPackage,
  sunbird ? null,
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
  patchStandalone = withPatches && sunbird == null;
  sources = lib.importJSON (if patchStandalone then ./patched-sources.json else ./sources.json);
  selectedChannel =
    if channel != null then
      channel
    else if sources ? "${system}-canary" then
      "canary"
    else
      "development";
  sourceSystems =
    release:
    map (lib.strings.removeSuffix "-${release}") (
      builtins.filter (lib.strings.hasSuffix "-${release}") (builtins.attrNames sources)
    );
  platforms =
    if sunbird != null && sunbird ? phoenixSource then
      sunbird.meta.platforms
    else if channel == null then
      lib.lists.unique (sourceSystems "canary" ++ sourceSystems "development")
    else
      sourceSystems channel;
  mkPackage = if useFHSEnv then buildFHSEnv else stdenvNoCC.mkDerivation;
  wrapperArgs = lib.escapeShellArgs (
    lib.concatMap (arg: [
      "--add-flag"
      arg
    ]) commandLineArgs
  );
  platform = callPackage (if isDarwin then ./darwin.nix else ./linux.nix) (
    {
      inherit wrapperArgs;
    }
    // lib.optionalAttrs isLinux {
      inherit commandLineArgs sunbird useFHSEnv;
    }
  );
in
assert lib.assertMsg (!useFHSEnv || isLinux) "discord-phoenix: useFHSEnv is Linux-only";
assert lib.assertMsg (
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
        else if sunbird == null then
          "Discord's native Phoenix desktop client"
        else
          "Discord's native Phoenix desktop client with the Sunbird plugin runtime";
      longDescription =
        if patchStandalone then
          ''
            The host is patched so every account access gate evaluator returns true
            instead of checking the account's Phoenix experiments.
          ''
        else if sunbird != null then
          "Loads Sunbird from the Nix store."
        else
          "Uses Discord's original account eligibility and build expiry checks.";
      homepage = "https://discord.com/";
      license = lib.licenses.unfree;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      mainProgram = finalAttrs.pname;
      platforms = if useFHSEnv then lib.lists.intersectLists lib.platforms.linux platforms else platforms;
      maintainers = [ lib.maintainers._4evy ];
    };
    passthru = platformAttrs.passthru // {
      # Keep launcher options out of the expensive binary preparation
      payload = callPackage (if isDarwin then ./darwin-bundle.nix else ./linux-payload.nix) (
        {
          inherit (finalAttrs) src version;
          meta = finalAttrs.meta // {
            mainProgram = "discord-phoenix";
          };
          inherit patchStandalone;
          patcher = fetchFromGitHub (lib.importJSON ./patcher.json);
          inherit (callPackage ../../sunbird { }) expiryPatcher;
        }
        // lib.optionalAttrs isDarwin { inherit sunbird; }
      );
      source =
        if sunbird != null && sunbird ? phoenixSource then
          sunbird.phoenixSource
        else
          sources."${system}-${selectedChannel}"
            or (throw "Discord Phoenix ${selectedChannel} is unavailable on ${system}");
      tests = {
        desktop = callPackage ./test-desktop.nix { package = finalAttrs.finalPackage; };
      }
      // lib.optionalAttrs isLinux {
        launch =
          let
            test = callPackage ./test-launch.nix { package = finalAttrs.finalPackage; };
          in
          if isAarch64 then
            test.extend {
              modules = [
                {
                  # Hosted ARM Linux runners use software emulation
                  requiredFeatures.kvm = false;
                  nodes.machine.virtualisation.cores = 2;
                  # Keep guest boot time out of the window assertion's deadline
                  testScript = lib.mkBefore "machine.connect()";
                }
              ];
            }
          else
            test;
      };
      updateScript = lib.getExe (
        callPackage (if patchStandalone then ./update-patched.nix else ./update.nix) { }
      );
    };
  }
)
