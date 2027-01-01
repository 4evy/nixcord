{
  lib,
  stdenvNoCC,
  fetchurl,
  branch,
  withKrisp,
  withDispatch,
  withNdi,
  source ? null,
}:
let
  platform =
    if stdenvNoCC.hostPlatform.isLinux then
      "linux"
    else if stdenvNoCC.hostPlatform.isDarwin then
      "osx"
    else
      throw "discord: unsupported platform '${stdenvNoCC.hostPlatform.system}'";
  variantKey = "${platform}-${branch}";
  selectedSource =
    if source != null then
      source
    else
      (lib.trivial.importJSON ./sources.json).${variantKey}
        or (throw "discord: no source defined for ${variantKey}");

  # The staged manifest and fetched modules must describe the same selection
  modules = builtins.removeAttrs selectedSource.modules (
    lib.lists.optional (!withKrisp) "discord_krisp"
    ++ lib.lists.optional (!withNdi) "discord_ndi"
    ++ lib.lists.optionals (!withDispatch) [
      "discord_dispatch"
      "discord_cloudsync"
    ]
  );
  fetchDistro = distro: fetchurl { inherit (distro) url hash; };
in
assert lib.asserts.assertMsg (
  (modules ? discord_cloudsync) == (modules ? discord_dispatch)
) "Discord: Dispatch and Cloud Sync must be packaged together";
{
  source = selectedSource;
  inherit (selectedSource) version;
  src = fetchDistro selectedSource.distro;
  moduleSrcs = lib.attrsets.mapAttrs (_: fetchDistro) modules;
  moduleVersions = lib.attrsets.mapAttrs (_: mod: mod.version) modules;
}
