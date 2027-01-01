{
  lib,
  fetchurl,
  gnutar,
  gzip,
  runCommandLocal,
  linkFarm,
  stdenvNoCC,
  catalog ? lib.trivial.importJSON ./catalog.json,
}:
let
  origins = import ./origins.nix catalog.registryRev;
  archive = fetchurl {
    url = "https://github.com/sunbird-tools/sunbird/releases/download/v${catalog.version}/site.tar.gz";
    inherit (catalog) hash;
  };
  inherit (stdenvNoCC.hostPlatform) isDarwin isAarch64;
  os = if isDarwin then "macos" else "linux";
  # Match Sunbird's PluginPlatform CPU families and aliases
  targets = [
    "desktop"
    os
  ]
  ++ map (cpu: "${os}-${cpu}") (
    if isAarch64 then
      [
        "arm"
        "arm64"
        "aarch64"
      ]
    else
      [
        "x86"
        "x86_64"
      ]
  );
  pluginInfo = lib.attrsets.filterAttrs (
    _: plugin:
    plugin.platforms == [ ] || lib.lists.any (target: builtins.elem target targets) plugin.platforms
  ) catalog.plugins;

  # A selection from one source should not fetch the other or unrelated releases
  file = name: plugin: "plugins/${name}.${plugin.format}";
  siteFiles = lib.attrsets.mapAttrsToList file (
    lib.attrsets.filterAttrs (_: plugin: !(plugin ? registry)) pluginInfo
  );
  site =
    runCommandLocal "sunbird-site-plugins-${catalog.version}"
      {
        nativeBuildInputs = [
          gnutar
          gzip
        ];
      }
      ''
        mkdir -p "$out"
        ${lib.strings.optionalString (siteFiles != [ ]) ''
          tar -xzf ${archive} -C "$out" -- ${lib.strings.escapeShellArgs siteFiles}
        ''}
      '';
  plugins = lib.attrsets.mapAttrs (
    name: plugin:
    if plugin ? registry then
      fetchurl {
        name = "${name}-${plugin.registry.version}.wasm";
        urls = map (origin: "${origin}/${name}/${plugin.registry.version}/plugin.wasm") origins;
        inherit (plugin.registry) hash;
      }
    else
      "${site}/${file name plugin}"
  ) pluginInfo;
  entries = lib.attrsets.mapAttrs' (
    name: plugin: lib.attrsets.nameValuePair (file name plugin) plugins.${name}
  ) pluginInfo;
in
(linkFarm "sunbird-plugin-catalog-${catalog.version}" entries).overrideAttrs {
  passthru = {
    inherit
      archive
      site
      pluginInfo
      plugins
      ;
  };
}
