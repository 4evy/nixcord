{
  lib,
  fetchurl,
  gnutar,
  gzip,
  runCommandLocal,
}:
let
  catalog = lib.importJSON ./catalog.json;
  origins = import ./origins.nix;
  archive = fetchurl {
    url = "https://github.com/sunbird-tools/sunbird/releases/download/v${catalog.version}/site.tar.gz";
    inherit (catalog) hash;
  };
  site = lib.filterAttrs (_: plugin: !(plugin ? registry)) catalog.plugins;
  external = lib.filterAttrs (_: plugin: plugin ? registry) catalog.plugins;
  files = lib.mapAttrsToList (name: plugin: "plugins/${name}.${plugin.format}") site;
  installPlugin =
    name: plugin:
    let
      src = fetchurl {
        name = "${name}-${plugin.registry.version}.wasm";
        urls = map (origin: "${origin}/${name}/${plugin.registry.version}/plugin.wasm") origins;
        inherit (plugin.registry) hash;
      };
    in
    ''install -m444 ${src} "$out/plugins/${name}.wasm"'';
in
runCommandLocal "sunbird-plugin-catalog-${catalog.version}"
  {
    nativeBuildInputs = [
      gnutar
      gzip
    ];
  }
  ''
    mkdir -p "$out/plugins"
    ${lib.optionalString (files != [ ]) ''
      tar -xzf ${archive} -C "$out" -- ${lib.escapeShellArgs files}
    ''}
    ${lib.concatMapAttrsStringSep "\n" installPlugin external}
  ''
