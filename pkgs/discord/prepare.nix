{
  lib,
  asar,
  patchStockUpdater,
  patchLauncher ? null,
  resourcesDir,
  modulesDir,
  withOpenASAR,
  hasKrispModule,
  krispModule,
  patchVoiceKrisp,
  ...
}:
lib.strings.optionalString (!withOpenASAR) ''
  host_asar="${resourcesDir}/app.asar"
  ${lib.meta.getExe asar} extract "$host_asar" discord-host-asar
  ${lib.meta.getExe patchStockUpdater} discord-host-asar/bundle.js ${
    lib.strings.optionalString (patchLauncher != null) "--build-info"
  }
  rm "$host_asar"
  ${lib.meta.getExe asar} pack discord-host-asar "$host_asar"
  rm --recursive discord-host-asar
''
# Desktop core owns renderer-requested relaunches even with an OpenASAR host
# The launcher restages modules; explicit argv retains wrapper and user flags
+ lib.strings.optionalString (patchLauncher != null) ''
  core_asar="${modulesDir}/discord_desktop_core/core.asar"
  ${lib.meta.getExe asar} extract "$core_asar" discord-core-asar
  ${lib.meta.getExe patchLauncher} core discord-core-asar/bundle.js --build-info "${modulesDir}"
  rm "$core_asar"
  ${lib.meta.getExe asar} pack discord-core-asar "$core_asar"
  rm --recursive discord-core-asar
''
+ lib.strings.optionalString hasKrispModule ''
  rm --recursive --force "${modulesDir}/discord_krisp"
  mkdir --parents "${modulesDir}/discord_krisp"
  cp --recursive "${krispModule}/." "${modulesDir}/discord_krisp/"
  chmod --recursive u+w "${modulesDir}/discord_krisp"

  ${lib.meta.getExe patchVoiceKrisp} "${modulesDir}/discord_voice/index.js"
''
