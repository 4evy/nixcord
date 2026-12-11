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
in
runCommandLocal "${sunbird.name}-with-plugins"
  {
    meta = sunbird.meta or { };
    passthru = lib.optionalAttrs (sunbird ? phoenixSource) { inherit (sunbird) phoenixSource; };
    nativeBuildInputs = [ jq ];
  }
  ''
    mkdir -p "$out/lib"
    cp --reflink=auto ${sunbird}/lib/${library} "$out/lib/${library}"
    # Sunbird reads this bundle beside its loaded library on both desktop platforms
    (
      ${lib.concatMapAttrsStringSep "\n" (
        name: src:
        let
          wasm = lib.hasSuffix ".wasm" (toString src);
          key = if wasm then "${name}.wasm" else name;
          file = lib.escapeShellArg "${src}";
        in
        (if wasm then "base64 --wrap=0 ${file}" else "cat -- ${file}")
        + " | jq --raw-input --slurp --arg name ${lib.escapeShellArg key} '{($name): .}'"
      ) plugins}
    ) | jq --slurp add > "$out/lib/libplm.plugins.so"
  ''
