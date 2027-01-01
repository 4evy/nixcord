{
  lib,
  pkgs,
  homeDirectory,
  dorionProfile ? "default",
  dorionVencordSettings,
}:
let
  inherit (pkgs.stdenvNoCC.hostPlatform) isDarwin;
  find = if isDarwin then "/usr/bin/find" else lib.meta.getExe' pkgs.findutils "find";
  sqlite = "${lib.meta.getExe pkgs.sqlite} -batch -init /dev/null";

  dorionSettings =
    pkgs.runCommand "dorion-vencord-settings-utf16le"
      {
        settings = builtins.toJSON dorionVencordSettings;
        passAsFile = [ "settings" ];
        nativeBuildInputs = [ pkgs.iconv ];
      }
      ''
        iconv --from-code=UTF-8 --to-code=UTF-16LE "$settingsPath" > "$out"
      '';
in
''
  set -o errexit -o nounset -o pipefail

  webkit_base_dir=${
    lib.strings.escapeShellArg (
      if isDarwin then
        "${homeDirectory}/Library/WebKit/com.spikehd.dorion/WebsiteData/Default"
      else
        "${homeDirectory}/.local/share/dorion/profiles/${dorionProfile}/webdata/localstorage"
    )
  }

  if [[ -d "$webkit_base_dir" ]]; then
    ${find} "$webkit_base_dir" \( -name "*.sqlite3" -o -name "*.localstorage" \) -type f -print0 |
      while IFS= read -r -d ''' sqlite_file; do
        if has_settings=$(${sqlite} -readonly "$sqlite_file" \
          "SELECT EXISTS (SELECT 1 FROM ItemTable WHERE key = 'VencordSettings');" 2>/dev/null) &&
          [[ "$has_settings" == 1 ]]; then
          ${sqlite} "$sqlite_file" \
            "UPDATE ItemTable SET value = readfile('${dorionSettings}') WHERE key = 'VencordSettings';"
        fi
      done
  fi
''
