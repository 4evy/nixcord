{
  lib,
  stdenvNoCC,
  fetchurl,
  branch,
  withKrisp,
  source ? null,
}:
let
  variantKey = "${if stdenvNoCC.hostPlatform.isLinux then "linux" else "osx"}-${branch}";
  selectedSource =
    if source != null then
      source
    else
      (lib.trivial.importJSON ./sources.json).${variantKey}
        or (throw "discord: no source defined for ${variantKey}");

  # The staged manifest and fetched modules must describe the same selection
  modules =
    if withKrisp then
      selectedSource.modules
    else
      builtins.removeAttrs selectedSource.modules [ "discord_krisp" ];
  fetchDistro = distro: fetchurl { inherit (distro) url hash; };
in
{
  source = selectedSource;
  inherit (selectedSource) version;
  src = fetchDistro selectedSource.distro;
  moduleSrcs = lib.attrsets.mapAttrs (_: fetchDistro) modules;
  moduleVersions = lib.attrsets.mapAttrs (_: mod: mod.version) modules;
}
