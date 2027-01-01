{
  lib,
  jq,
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
      cp --recursive --reflink=auto "${payload}/." "$out/"
      chmod --recursive u+w "$out"
    ''
)
+ lib.strings.optionalString withOpenASAR ''
  cp --force "${openasar}" "${resourcesDir}/app.asar"
  chmod u+w "${resourcesDir}/app.asar"
''
+ lib.strings.optionalString (mod != null) ''
  mv "${resourcesDir}/app.asar" "${resourcesDir}/_app.asar"
  mkdir "${resourcesDir}/app.asar"
  echo '{"name":"discord","main":"index.js"}' > "${resourcesDir}/app.asar/package.json"
  printf '%s\n' ${lib.strings.escapeShellArg "require(${builtins.toJSON mod.patcher})${mod.invoke or ""}"} > "${resourcesDir}/app.asar/index.js"
''
+ ''
  # Select the local module loader instead of Discord's native updater
  ${lib.meta.getExe jq} --compact-output ${
    if launcherPath == null then
      lib.strings.escapeShellArg ".disableUpdater = true"
    else
      ''--arg launcher "${launcherPath}" '.disableUpdater = true | .launcherPath = $launcher' ''
  } "${resourcesDir}/build_info.json" > "${resourcesDir}/build_info.json.tmp"
  mv "${resourcesDir}/build_info.json.tmp" "${resourcesDir}/build_info.json"
''
