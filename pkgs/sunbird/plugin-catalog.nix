{
  lib,
  fetchurl,
  gnutar,
  gzip,
  runCommandLocal,
}:
let
  catalog = lib.importJSON ./plugin-catalog.json;
  archive = fetchurl {
    url = "https://github.com/sunbird-tools/sunbird/releases/download/v${catalog.version}/site.tar.gz";
    inherit (catalog) hash;
  };
  files = lib.mapAttrsToList (name: plugin: "plugins/${name}.${plugin.format}") catalog.plugins;
in
runCommandLocal "sunbird-plugin-catalog-${catalog.version}"
  {
    nativeBuildInputs = [
      gnutar
      gzip
    ];
  }
  ''
    mkdir -p "$out"
    tar -xzf ${archive} -C "$out" -- ${lib.escapeShellArgs files}
  ''
