{
  lib,
  stdenv,
  autoPatchelfHook,
  addDriverRunpath,
  copyDesktopItems,
  makeShellWrapper,
  mesa,
  wrapGAppsHook3,
  host,
  runtime,
  payloadInputs,
  installIcons,
  installPayload,
  sunbird,
  commandLineArgs,
}:
finalAttrs: {
  strictDeps = true;
  dontUnpack = true;
  dontStrip = true;
  dontWrapGApps = true;
  nativeBuildInputs = payloadInputs ++ [
    autoPatchelfHook
    copyDesktopItems
    makeShellWrapper
    wrapGAppsHook3
  ];
  buildInputs = runtime.linked ++ runtime.dlopen ++ runtime.gstPlugins ++ [ stdenv.cc.cc.lib ];
  autoPatchelfFlags = [ "--preserve-origin" ];
  # dlopen can originate in a shared library, not just the executable
  appendRunpaths = map (pkg: "${lib.getLib pkg}/lib") runtime.dlopen ++ [
    "${addDriverRunpath.driverLink}/lib"
  ];
  desktopItems = [ finalAttrs.passthru.desktopItem ];
  installPhase = ''
    runHook preInstall
    app="$out/opt/${finalAttrs.pname}"
    ${installPayload}
    mkdir -p "$out/bin" "$out/share"
    ln -s "$app/share/doc" "$out/share/doc"
    ${installIcons}
    runHook postInstall
  '';
  preFixup = ''
    # Host ICDs on non-NixOS may depend on libraries outside the Nix closure
    makeShellWrapper "$out/opt/${finalAttrs.pname}/bin/${host}" "$out/bin/${finalAttrs.pname}" \
      --run 'if [[ ! -d ${addDriverRunpath.driverLink}/share/vulkan/icd.d && -z $VK_ADD_DRIVER_FILES ]]; then
        export VK_ADD_DRIVER_FILES=${mesa}/share/vulkan/icd.d
      fi' \
      "''${gappsWrapperArgs[@]}" \
      ${lib.optionalString (sunbird != null) "--prefix LD_PRELOAD : ${sunbird}/lib/libphoenix.so"} \
      ${
        lib.escapeShellArgs (
          lib.concatMap (arg: [
            "--add-flag"
            arg
          ]) commandLineArgs
        )
      } \
      --suffix PATH : ${lib.makeBinPath runtime.tools}
  '';
}
