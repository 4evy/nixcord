{
  lib,
  moonlight,
  fetchurl,
  runCommandLocal,
  asar,
  callPackage,
  gh,
  writeShellApplication,
  pluginCatalog ? lib.trivial.importJSON ./catalog.json,
  pluginArchives ? { },
  extraPlugins ? { },
  extraPatches ? [ ],
  patcherPath ? "injector.js",
}:
let
  published = lib.attrsets.filterAttrs (_: plugin: plugin ? hash) pluginCatalog.plugins;
  fetchArchive =
    id: plugin:
    fetchurl {
      url = "https://raw.githubusercontent.com/moonlight-mod/extensions-dist/${pluginCatalog.revision}/exts/${id}.asar";
      inherit (plugin) hash;
    };
  unpack =
    id: archive:
    assert lib.asserts.assertMsg
      (!(pluginCatalog.plugins ? ${id}) || pluginCatalog.plugins.${id}.apiLevel == pluginCatalog.apiLevel)
      "Moonlight extension '${id}' does not target API ${toString pluginCatalog.apiLevel} and cannot be loaded";
    runCommandLocal "moonlight-extension-${id}" { } ''
      ${lib.meta.getExe asar} extract ${archive} "$out"
    '';
in
# Keep the Nixpkgs runtime's disabled self-updater and bundled core extensions
moonlight.overrideAttrs (
  finalAttrs: old: {
    patches = (old.patches or [ ]) ++ extraPatches;
    passthru = (old.passthru or { }) // {
      inherit pluginCatalog patcherPath;
      pluginInfo = pluginCatalog.plugins;
      # Catalog entries follow the API check; custom archives unpack directly
      pluginArchives = lib.attrsets.mapAttrs fetchArchive published // pluginArchives;
      plugins = lib.attrsets.mapAttrs unpack finalAttrs.passthru.pluginArchives // extraPlugins;
      # Core manifests follow the runtime. Registry releases move independently
      updateScript = lib.meta.getExe (writeShellApplication {
        name = "update-moonlight";
        runtimeInputs = [
          (callPackage ../../nix/bun/bun.nix { })
          gh
        ];
        text = ''
          exec bun pkgs/moonlight/update.ts "${finalAttrs.src}" "$@"
        '';
      });
      tests = (old.passthru.tests or { }) // {
        catalog-sync =
          assert lib.asserts.assertMsg (finalAttrs.version == pluginCatalog.version)
            "Moonlight catalog version (${pluginCatalog.version}) does not match runtime (${finalAttrs.version})";
          let
            sampleArchive = runCommandLocal "moonlight-custom-ext.asar" { } ''
              mkdir src
              printf '{"id":"customExt","apiLevel":2}\n' > src/manifest.json
              ${lib.meta.getExe asar} pack src "$out"
            '';
            custom = callPackage ./. {
              pluginArchives.customExt = sampleArchive;
            };
          in
          runCommandLocal "moonlight-test-catalog" { } ''
            test -f "${custom.plugins.customExt}/manifest.json"
            touch "$out"
          '';
      };
    };
  }
)
