{
  bun,
  lib,
  fetchurl,
  stdenvNoCC,
}:
let
  version = "1.5.0";
in
# Bun 1.4.3 supports the scoped overrides needed by upstream catalog dependencies
if lib.strings.versionAtLeast bun.version version then
  bun
else
  bun.overrideAttrs (
    finalAttrs: previous:
    let
      fetchArchive =
        archive: hash:
        fetchurl {
          url = "https://github.com/oven-sh/bun/releases/download/bun-v${finalAttrs.version}/${archive}.zip";
          inherit hash;
        };
    in
    {
      inherit version;
      src = finalAttrs.passthru.sources.${stdenvNoCC.hostPlatform.system};
      passthru = previous.passthru // {
        sources = {
          aarch64-darwin = fetchArchive "bun-darwin-aarch64" "sha256-8ZTCyXwYzzseVbW+hrzG8x2PthThltomaYbfRAJ+bmc=";
          aarch64-linux = fetchArchive "bun-linux-aarch64" "sha256-JPAjC8twdHz0iSAZeiK6TgV9Z2NjgaOnZLanf3Bi8Vk=";
          x86_64-linux = fetchArchive "bun-linux-x64-baseline" "sha256-leV+7L4V1FcLA1O60Onu4zZWyKTlM67oZ3ga2+LacB0=";
        };
      };
      meta = previous.meta // {
        platforms = builtins.attrNames finalAttrs.passthru.sources;
      };
    }
  )
