{
  lib,
  stdenv,
  stdenvNoCC,
  buildFHSEnv,
  fetchurl,
  fetchFromGitHub,
  callPackage,
  sunbird ? null,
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
  sources = lib.importJSON ./sources.json;
  mkPackage =
    if isDarwin then
      stdenvNoCC.mkDerivation
    else if useFHSEnv then
      buildFHSEnv
    else
      stdenv.mkDerivation;
  platform = callPackage (if isDarwin then ./darwin.nix else ./linux.nix) (
    { inherit patcher sunbird; } // lib.optionalAttrs isLinux { inherit useFHSEnv; }
  );
  patcher = fetchFromGitHub {
    owner = "Vendicated";
    repo = "DiscordPhoenixPatcher";
    rev = "59f0e8428f8c8bd7fa6077abc4e9abd19b0e3f53";
    hash = "sha256-9v4pgxkCI/lNxeCyZDPoxkPYJ+EL9lU4ULfQOOFWI4Q=";
  };
in
assert lib.assertMsg (!useFHSEnv || isLinux) "discord-phoenix: useFHSEnv is Linux-only";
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
        if sunbird == null then
          "Discord's native Phoenix desktop client with its account access gate patched"
        else
          "Discord's native Phoenix desktop client with the Sunbird plugin runtime";
      longDescription =
        if sunbird == null then
          ''
            The host is patched so every account access gate evaluator returns true
            instead of checking the account's Phoenix experiments.
          ''
        else
          "Loads Sunbird from the Nix store.";
      homepage = "https://discord.com/";
      license = lib.licenses.unfree;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      mainProgram = finalAttrs.pname;
      platforms =
        if useFHSEnv then
          lib.intersectLists lib.platforms.linux (builtins.attrNames sources)
        else
          builtins.attrNames sources;
      maintainers = [ lib.maintainers._4evy ];
    };
    passthru = (platformAttrs.passthru or { }) // {
      source =
        if sunbird != null && sunbird ? phoenixSource then
          sunbird.phoenixSource
        else
          sources.${system} or (throw "Discord Phoenix is unavailable on ${system}");
      updateScript = lib.getExe (callPackage ./update.nix { });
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
    };
  }
)
