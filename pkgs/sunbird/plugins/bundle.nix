{
  lib,
  python314,
  quickjs-ng,
  runCommandLocal,
  stdenvNoCC,
  sunbird,
  plugins,
  wasm-tools,
}:
let
  library = "libphoenix${stdenvNoCC.hostPlatform.extensions.sharedLibrary}";
  available = (sunbird.plugins or { }) // plugins;
in
runCommandLocal "${sunbird.name}-with-plugins"
  {
    meta = sunbird.meta or { };
    passthru =
      builtins.intersectAttrs {
        phoenixSource = null;
        pluginInfo = null;
        pluginCatalog = null;
      } sunbird
      // {
        plugins = available;
        bundledPlugins = plugins;
      }
      // lib.attrsets.optionalAttrs (sunbird ? withPlugins) {
        withPlugins =
          selection:
          sunbird.withPlugins (
            plugins // (if lib.trivial.isFunction selection then selection available else selection)
          );
      };
    __structuredAttrs = true;
    pluginFiles = builtins.toJSON (
      lib.attrsets.mapAttrs (
        name: src:
        assert lib.asserts.assertMsg (
          builtins.match "[A-Za-z0-9_-]+" name != null
        ) "sunbird: invalid plugin name '${name}'";
        "${src}"
      ) plugins
    );
    nativeBuildInputs = [
      quickjs-ng
      wasm-tools
    ];
  }
  ''
    mkdir -p "$out/lib"
    # Sunbird locates the bundle next to its loaded library, not a symlink
    cp --reflink=auto ${sunbird}/lib/${library} "$out/lib/${library}"
    ${python314.interpreter} ${./bundle-plugins.py} <<< "$pluginFiles" > "$out/lib/libplm.plugins.so"
  ''
