{
  lib,
  python3,
  asar,
  patchStockUpdater,
  patchLauncher ? null,
  launcherPath ? null,
  resourcesDir,
  modulesDir,
  withOpenASAR,
  openasar,
  mod,
  hasKrispModule,
  krispModule,
  patchVoiceKrisp,
  krispRuntimePath,
  ...
}:
assert (patchLauncher == null) == (launcherPath == null);
lib.strings.optionalString withOpenASAR ''
  cp --force ${openasar} "${resourcesDir}/app.asar"
''
+ lib.strings.optionalString (mod != null) ''
  mv "${resourcesDir}/app.asar" "${resourcesDir}/_app.asar"
  mkdir "${resourcesDir}/app.asar"
  echo '{"name":"discord","main":"index.js"}' > "${resourcesDir}/app.asar/package.json"
  printf '%s\n' ${lib.strings.escapeShellArg "require(${builtins.toJSON mod.patcher})${mod.invoke or ""}"} > "${resourcesDir}/app.asar/index.js"
''
+ ''
  # Select the local module loader instead of Discord's native updater
  ${python3.interpreter} - "${resourcesDir}/build_info.json" ${
    lib.strings.optionalString (launcherPath != null) ''"${launcherPath}"''
  } <<'PY'
  import json
  import sys
  from pathlib import Path

  path = Path(sys.argv[1])
  data = json.loads(path.read_text())
  data["disableUpdater"] = True
  ${lib.strings.optionalString (launcherPath != null) ''data["launcherPath"] = sys.argv[2]''}
  path.write_text(json.dumps(data) + "\n")
  PY
''
+ lib.strings.optionalString (!withOpenASAR) ''
  host_asar="${resourcesDir}/${if mod != null then "_app.asar" else "app.asar"}"
  ${lib.meta.getExe asar} extract "$host_asar" discord-host-asar
  ${lib.meta.getExe patchStockUpdater} discord-host-asar/bundle.js
  ${lib.strings.optionalString (patchLauncher != null) ''
    ${lib.meta.getExe patchLauncher} host discord-host-asar/bundle.js "${launcherPath}"
  ''}
  rm "$host_asar"
  ${lib.meta.getExe asar} pack discord-host-asar "$host_asar"
  rm --recursive discord-host-asar
''
# Desktop core owns renderer-requested relaunches even with an OpenASAR host
# The launcher restages modules; explicit argv retains wrapper and user flags
+ lib.strings.optionalString (patchLauncher != null) ''
  core_asar="${modulesDir}/discord_desktop_core/core.asar"
  ${lib.meta.getExe asar} extract "$core_asar" discord-core-asar
  ${lib.meta.getExe patchLauncher} core discord-core-asar/bundle.js "${launcherPath}" "${modulesDir}"
  rm "$core_asar"
  ${lib.meta.getExe asar} pack discord-core-asar "$core_asar"
  rm --recursive discord-core-asar
''
+ lib.strings.optionalString hasKrispModule ''
  rm --recursive --force "${modulesDir}/discord_krisp"
  mkdir --parents "${modulesDir}/discord_krisp"
  cp --recursive "${krispModule}/." "${modulesDir}/discord_krisp/"
  chmod --recursive u+w "${modulesDir}/discord_krisp"

  ${lib.meta.getExe patchVoiceKrisp} \
    "${modulesDir}/discord_voice/index.js" \
    ${lib.strings.escapeShellArg krispRuntimePath}
''
