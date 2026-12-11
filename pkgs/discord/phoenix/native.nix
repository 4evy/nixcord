{
  lib,
  stdenv,
  autoPatchelfHook,
  addDriverRunpath,
  copyDesktopItems,
  makeShellWrapper,
  mesa,
  patchelf,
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
    patchelf
    wrapGAppsHook3
  ];
  buildInputs =
    runtime.linked
    ++ runtime.dlopen
    ++ runtime.gioModules
    ++ runtime.gstPlugins
    ++ [ stdenv.cc.cc.lib ];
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
    # The helper clears its environment and dlopens the downloaded OpenH264
    # codec by fd, so it must load the codec's C++ runtime at startup
    helper="$app/lib/discord-phoenix/discord-openh264-helper"
    if [[ -x "$helper" ]]; then
      patchelf --add-needed libstdc++.so.6 "$helper"
    fi
    mkdir -p "$out/bin" "$out/share"
    ln -s "$app/share/doc" "$out/share/doc"
    ${installIcons}
    runHook postInstall
  '';
  preFixup = ''
    # Host drivers may depend on libraries outside the Nix closure
    makeShellWrapper "$out/opt/${finalAttrs.pname}/bin/${host}" "$out/bin/${finalAttrs.pname}" \
      --run '
        if [[ ! -d ${addDriverRunpath.driverLink}/share/vulkan/icd.d &&
              ! -v VK_DRIVER_FILES && ! -v VK_ICD_FILENAMES && ! -v VK_ADD_DRIVER_FILES ]]; then
          export VK_DRIVER_FILES=${mesa}/share/vulkan/icd.d
          if [[ ! -v VK_IMPLICIT_LAYER_PATH && ! -v VK_ADD_IMPLICIT_LAYER_PATH ]]; then
            export VK_ADD_IMPLICIT_LAYER_PATH=${mesa}/share/vulkan/implicit_layer.d
          fi
        fi
        if [[ ! -d ${addDriverRunpath.driverLink}/share/glvnd/egl_vendor.d &&
              ! -v __EGL_VENDOR_LIBRARY_DIRS && ! -v __EGL_VENDOR_LIBRARY_FILENAMES ]]; then
          export __EGL_VENDOR_LIBRARY_DIRS=${mesa}/share/glvnd/egl_vendor.d
        fi
        if [[ ! -d ${addDriverRunpath.driverLink}/lib/dri && ! -v LIBVA_DRIVERS_PATH ]]; then
          export LIBVA_DRIVERS_PATH=${mesa}/lib/dri
        fi
      ' \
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
