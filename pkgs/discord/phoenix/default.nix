{
  lib,
  stdenv,
  stdenvNoCC,
  buildFHSEnv,
  fetchurl,
  fetchFromGitHub,
  applyPatches,
  callPackage,
  sunbird ? null,
  # Linux compatibility mode for software expecting conventional library paths
  useFHSEnv ? false,
}:
let
  inherit (stdenvNoCC.hostPlatform) isDarwin isLinux system;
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
  # The pinned revision predates 2.0.101024, hence the local patch
  patcher = applyPatches {
    src = fetchFromGitHub {
      owner = "Vendicated";
      repo = "DiscordPhoenixPatcher";
      rev = "d832927885590c29d9d800a48f1cbb631df428ac";
      hash = "sha256-PZliEFn5HHtSTxA3m9dvXgJ24+jKVfTs97WKnpvyZVE=";
    };
    patches = [ ./patch/patcher.patch ];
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
        launch = callPackage ./test-launch.nix { package = finalAttrs.finalPackage; };
      };
    };
  }
)
