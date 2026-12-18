{
  lib,
  pkgs,
  homeDirectory,
  dorionVencordSettings,
}:
let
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
      if pkgs.stdenvNoCC.hostPlatform.isDarwin then
        "${homeDirectory}/Library/WebKit/com.spikehd.dorion/WebsiteData/Default"
      else
        "${homeDirectory}/.local/share/dorion/profiles/default/webdata/localstorage"
    )
  }

  while IFS= read -r -d ''' sqlite_file; do
    if ${lib.meta.getExe pkgs.sqlite} "$sqlite_file" "SELECT COUNT(*) FROM ItemTable WHERE key = 'VencordSettings';" 2>/dev/null | ${lib.meta.getExe pkgs.gnugrep} --quiet "1"; then
      ${lib.meta.getExe pkgs.sqlite} "$sqlite_file" \
        "UPDATE ItemTable SET value = readfile('${dorionSettings}') WHERE key = 'VencordSettings';"
    fi
  done < <(find "$webkit_base_dir" \( -name "*.sqlite3" -or -name "*.localstorage" \) -type f -print0 2>/dev/null)
''
