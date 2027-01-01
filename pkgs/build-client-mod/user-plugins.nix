{ lib }:
userPlugins: old:
let
  flags =
    old.buildFlags or [
      "--standalone"
      "--disable-updater"
    ];
in
{
  buildFlags =
    if userPlugins == { } then flags else lib.lists.remove "--standalone" flags ++ [ "--dev" ];
  postPatch =
    (old.postPatch or "")
    + lib.strings.optionalString (userPlugins != { }) ''
      mkdir --parents src/userplugins
      ${lib.strings.concatMapAttrsStringSep "\n" (
        name: path:
        "cp --recursive ${lib.strings.escapeShellArg "${path}"} src/userplugins/${lib.strings.escapeShellArg name}"
      ) userPlugins}
    '';
}
