{
  lib,
  addDriverRunpath,
  makeShellWrapper,
  mesa,
  shared-mime-info,
  stdenvNoCC,
  wrapGAppsHook3,
  runtime,
  installDesktop,
  unwrapped,
  runtimeLibrary,
  withSunbird,
  trayPython,
  wrapperArgs,
}:
finalAttrs: {
  strictDeps = true;
  dontUnpack = true;
  dontWrapGApps = true;
  nativeBuildInputs = [
    makeShellWrapper
    wrapGAppsHook3
  ];
  # Only the unwrapped payload needs the ELF link dependencies
  buildInputs = runtime.dlopen ++ runtime.gioModules ++ runtime.gstPlugins;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin" "$out/opt"
    ln -s ${unwrapped} "$out/opt/${finalAttrs.pname}"
    ${installDesktop}
    runHook postInstall
  '';
  preFixup = ''
    # Host drivers may depend on libraries outside the Nix closure
    makeShellWrapper "${lib.meta.getExe unwrapped}" "$out/bin/${finalAttrs.pname}" \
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
          # Keep distro drivers not supplied by Mesa (e.g. Intel iHD) visible
          export LIBVA_DRIVERS_PATH=${mesa}/lib/dri:/usr/lib/dri:/usr/lib64/dri:/usr/lib/${stdenvNoCC.hostPlatform.parsed.cpu.name}-linux-gnu/dri
        fi
      ' \
      "''${gappsWrapperArgs[@]}" \
      --suffix XDG_DATA_DIRS : ${shared-mime-info}/share \
      ${
        lib.strings.optionalString withSunbird ''
          --set SUNBIRD "$out/bin/${finalAttrs.pname}" \
          --set SUNBIRD_TRAY_PYTHON ${trayPython}/bin/python3 \
        ''
        + lib.strings.optionalString (runtimeLibrary != null) ''
          --prefix LD_PRELOAD : ${runtimeLibrary} \
        ''
      }\
      ${wrapperArgs} \
      --suffix PATH : ${lib.strings.makeBinPath runtime.tools}
  '';
}
