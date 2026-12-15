{
  bun,
  lib,
  fetchurl,
  stdenvNoCC,
}:
let
  version = "1.4.5";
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
          aarch64-darwin = fetchArchive "bun-darwin-aarch64" "sha256-tda8LhPK8U5XyJZh6J79Bz/xYWW0G/5DiCYWQQYJzRA=";
          aarch64-linux = fetchArchive "bun-linux-aarch64" "sha256-GGVqO/DqVkH1eWrkITt1JVV5pwoP3tLzN5M3hVaM34Q=";
          x86_64-linux = fetchArchive "bun-linux-x64-baseline" "sha256-3LI6GKHC//EtV7zvaW27tC62f94p9DgW7LWVRZokxGM=";
        };
      };
      meta = previous.meta // {
        platforms = builtins.attrNames finalAttrs.passthru.sources;
      };
    }
  )
