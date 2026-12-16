{
  lib,
  moonlight,
  fetchurl,
  runCommandLocal,
  asar,
  callPackage,
  gh,
  writeShellApplication,
}:
let
  catalog = lib.trivial.importJSON ./catalog.json;
  pluginInfo = catalog.plugins;
  published = lib.attrsets.filterAttrs (_: plugin: plugin ? hash) pluginInfo;
  plugins = lib.attrsets.mapAttrs (
    id: plugin:
    let
      archive = fetchurl {
        url = "https://raw.githubusercontent.com/moonlight-mod/extensions-dist/${catalog.revision}/exts/${id}.asar";
        inherit (plugin) hash;
      };
    in
    assert lib.asserts.assertMsg (plugin.apiLevel == catalog.apiLevel)
      "Moonlight extension '${id}' does not target API ${toString catalog.apiLevel} and cannot be loaded";
    runCommandLocal "moonlight-extension-${id}" { } ''
      ${lib.meta.getExe asar} extract ${archive} "$out"
    ''
  ) published;
in
# Keep the Nixpkgs runtime's disabled self-updater and bundled core extensions
moonlight.overrideAttrs (old: {
  passthru = old.passthru // {
    inherit pluginInfo plugins;
    # Core manifests follow the packaged runtime; registry releases move independently
    updateScript = lib.meta.getExe (writeShellApplication {
      name = "update-moonlight";
      runtimeInputs = [
        (callPackage ../../nix/bun/bun.nix { })
        gh
      ];
      text = ''
        exec bun pkgs/moonlight/update.ts ${lib.strings.escapeShellArg moonlight.version}
      '';
    });
  };
})
