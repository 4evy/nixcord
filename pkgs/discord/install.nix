{
  lib,
  python3,
  launcherPath ? null,
  resourcesDir,
  withOpenASAR,
  openasar,
  mod,
  payload ? null,
  ...
}@args:
# A standalone install can also start from an extracted distro
(
  if payload == null then
    import ./prepare.nix args
  else
    ''
      cp --recursive --reflink=auto ${payload}/. "$out/"
      chmod --recursive u+w "$out"
    ''
)
+ lib.strings.optionalString withOpenASAR ''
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
