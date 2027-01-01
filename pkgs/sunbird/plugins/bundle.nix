{
  lib,
  callPackage,
  cctools,
  python314,
  quickjs-ng,
  rcodesign,
  runCommandLocal,
  stdenvNoCC,
  sunbird,
  wasm-tools,
}:
let
  inherit (stdenvNoCC.hostPlatform) isDarwin;
  libraryPath =
    sunbird.libraryPath or "lib/libphoenix${stdenvNoCC.hostPlatform.extensions.sharedLibrary}";
  python = python314.withPackages (ps: [ ps.msgspec ]);
  catalog = sunbird.plugins or (callPackage ./catalog.nix { }).plugins;

  plugin =
    available: src:
    if builtins.isString src && !lib.strings.hasPrefix "/" src then
      lib.attrsets.nameValuePair src (
        available.${src}
          or (throw "sunbird: plugin '${src}' is unavailable on ${stdenvNoCC.hostPlatform.system}")
      )
    else
      let
        srcPath = "${src}";
        matched = lib.lists.findFirst (name: "${available.${name}}" == srcPath) null (
          builtins.attrNames available
        );
        file = if lib.attrsets.isDerivation src then src.name else baseNameOf src;
        stem = builtins.match "(.*)\\.([Jj][Ss]|[Ww][Aa][Ss][Mm])" file;
        name =
          if matched != null then
            matched
          else if stem == null then
            file
          else
            builtins.head stem;
      in
      lib.attrsets.nameValuePair (builtins.unsafeDiscardStringContext name) src;

  bundle =
    previous: selection:
    let
      available = catalog // previous;
      selected = if lib.trivial.isFunction selection then selection available else selection;
      added =
        if builtins.isList selected then
          let
            files = builtins.listToAttrs (map (plugin available) selected);
          in
          assert lib.asserts.assertMsg (
            builtins.length selected == builtins.length (builtins.attrNames files)
          ) "sunbird: duplicate plugin names; use an attribute set to assign explicit names";
          files
        else
          selected;
      # Rebuild from the original loader so later selections can replace files
      bundledPlugins = previous // added;
      # Plugin compilation only depends on the selected files
      pluginBundle =
        runCommandLocal "sunbird-plugin-bundle"
          {
            __structuredAttrs = true;
            pluginFiles = builtins.toJSON (
              lib.attrsets.mapAttrs (
                name: src:
                assert lib.asserts.assertMsg (
                  builtins.match "[A-Za-z0-9_-]{1,64}" name != null
                ) "sunbird: invalid plugin name '${name}'";
                "${src}"
              ) bundledPlugins
            );
            nativeBuildInputs = [
              quickjs-ng
              wasm-tools
            ];
          }
          ''
            ${python.interpreter} ${./bundle-plugins.py} <<< "$pluginFiles" > "$out"
          '';
    in
    if bundledPlugins == { } then
      sunbird
    else
      runCommandLocal "${sunbird.name}-with-plugins"
        {
          nativeBuildInputs = lib.lists.optionals isDarwin [
            cctools
            rcodesign
          ];
          meta = sunbird.meta or { };
          passthru =
            builtins.intersectAttrs {
              expiryPatcher = null;
              phoenixSource = null;
              pluginInfo = null;
              pluginCatalog = null;
              version = null;
            } sunbird
            // {
              inherit bundledPlugins pluginBundle libraryPath;
              plugins = catalog // bundledPlugins;
              unwrapped = sunbird;
              withPlugins = bundle bundledPlugins;
            };
        }
        ''
          mkdir -p "$out/lib"
          # Sunbird locates the bundle next to its loaded library, not a symlink
          cp --reflink=auto ${sunbird}/${libraryPath} "$out/${libraryPath}"
          ${lib.strings.optionalString isDarwin ''
            chmod u+w "$out/${libraryPath}"
            install_name_tool -id "$out/${libraryPath}" "$out/${libraryPath}"
            rcodesign sign --config-file /dev/null "$out/${libraryPath}"
          ''}
          cp --reflink=auto ${pluginBundle} "$out/lib/libplm.plugins.so"
        '';
in
bundle { }
