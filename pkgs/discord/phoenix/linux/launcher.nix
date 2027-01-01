{
  lib,
  makeShellWrapper,
  shared-mime-info,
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
    makeShellWrapper "${lib.meta.getExe unwrapped}" "$out/bin/${finalAttrs.pname}" \
      --run ${lib.strings.escapeShellArg runtime.driverEnv} \
      "''${gappsWrapperArgs[@]}" \
      --suffix XDG_DATA_DIRS : ${shared-mime-info}/share \
      ${
        lib.strings.optionalString withSunbird ''
          --set SUNBIRD "$out/bin/${finalAttrs.pname}" \
          --set SUNBIRD_DISCORD_VERSION ${lib.strings.escapeShellArg finalAttrs.version} \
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
