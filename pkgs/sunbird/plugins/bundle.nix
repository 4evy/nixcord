{
  lib,
  jq,
  runCommandLocal,
  stdenvNoCC,
  sunbird,
  plugins,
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
    nativeBuildInputs = [ jq ];
  }
  ''
    mkdir -p "$out/lib"
    cp --reflink=auto ${sunbird}/lib/${library} "$out/lib/${library}"
    # Sunbird reads this bundle beside its loaded library on both desktop platforms
    (
      ${lib.strings.concatMapAttrsStringSep "\n" (
        name: src:
        let
          wasm = lib.strings.hasSuffix ".wasm" (toString src);
          key = name + lib.strings.optionalString wasm ".wasm";
          file = lib.strings.escapeShellArg "${src}";
        in
        (if wasm then "base64 --wrap=0 ${file}" else "cat -- ${file}")
        + " | jq --raw-input --slurp --arg name ${lib.strings.escapeShellArg key} '{($name): .}'"
      ) plugins}
    ) | jq --slurp add > "$out/lib/libplm.plugins.so"
  ''
