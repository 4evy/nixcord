{
  lib,
  pkgs,
  homeDirectory,
  dorionConfigDir ? "${homeDirectory}/.config/dorion",
  dorionClientType ? "default",
  dorionProfile ? "default",
  dorionVencordSettings,
}:
let
  inherit (pkgs.stdenvNoCC.hostPlatform) isDarwin;
  find = if isDarwin then "/usr/bin/find" else lib.meta.getExe' pkgs.findutils "find";
  sqlite = "${lib.meta.getExe pkgs.sqlite} -batch -init /dev/null";

  origin =
    if
      builtins.elem dorionClientType [
        "ptb"
        "canary"
      ]
    then
      "https://${dorionClientType}.discord.com"
    else
      "https://discord.com";
  pluginName = "nixcord-vencord.js";
  # Dorion 7 runs user plugins after Vencord has cached its settings
  cefPlugin = pkgs.writeText pluginName ''
    ;(async () => {
      if (window !== window.top || location.origin !== ${builtins.toJSON origin}) return;
      const { core, window: windows } = window.__TAURI__;
      if (windows.getCurrentWindow().label !== "main") return;
      const folder = await core.invoke("get_current_profile_folder");
      if (folder.split("/").pop() !== ${builtins.toJSON dorionProfile}) return;

      ${builtins.readFile ./packages/dorion-merge.js}
      const settings = window.VencordNative.settings;
      const current = settings.get();
      const next = merge(current, JSON.parse(${builtins.toJSON (builtins.toJSON dorionVencordSettings)}));
      const changed = JSON.stringify(next) !== JSON.stringify(current);
      if (changed) await settings.set(next);

      // Disarm before reloading so startup migrations cannot trigger a loop
      if (await core.invoke("toggle_plugin", { name: "${pluginName}" }) && changed) location.reload();
    })().catch(error => console.error("Could not apply Nixcord settings", error));
  '';
  coreutils = "${pkgs.coreutils}/bin";
  setupCef = ''
    plugins=${lib.strings.escapeShellArg "${dorionConfigDir}/plugins"}
    registry="$plugins/plugins.json"
    plugin="$plugins/${pluginName}"
    # Dorion reports the default profile if the configured folder is missing
    ${coreutils}/mkdir -p -- "$plugins" "$data_root/dorion/profiles/$profile"
    if [[ -L "$registry" || ( -e "$plugin" && ! -L "$plugin" ) ]]; then
      echo "Nixcord: refusing to replace unmanaged Dorion plugin files in $plugins" >&2
      exit 1
    fi
    tmp=$(${coreutils}/mktemp "$registry.XXXXXX")
    trap '${coreutils}/rm -f -- "$tmp"' EXIT
    if [[ -f "$registry" ]]; then
      ${coreutils}/cat -- "$registry"
    else
      echo '{}'
    fi | ${lib.meta.getExe pkgs.jq} -es '
      if length == 1 and (.[0] | type) == "object" then
        .[0] | .["${pluginName}"] = {name:"Nixcord", enabled:true, preload:false}
      else error("Invalid Dorion plugin registry") end
    ' > "$tmp"
    ${coreutils}/ln -sfnT -- ${cefPlugin} "$plugin"
    ${coreutils}/mv -T -- "$tmp" "$registry"
    trap - EXIT
  '';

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
  setupWebKit = ''
    ${find} "$webkit_base_dir" \( -name "*.sqlite3" -o -name "*.localstorage" \) -type f -print0 |
      while IFS= read -r -d ''' sqlite_file; do
        if has_settings=$(${sqlite} -readonly "$sqlite_file" \
          "SELECT EXISTS (SELECT 1 FROM ItemTable WHERE key = 'VencordSettings');" 2>/dev/null) &&
          [[ "$has_settings" == 1 ]]; then
          ${sqlite} "$sqlite_file" \
            "UPDATE ItemTable SET value = readfile('${dorionSettings}') WHERE key = 'VencordSettings';"
        fi
      done
  '';
in
''
  set -o errexit -o nounset -o pipefail
  home_dir=${lib.strings.escapeShellArg homeDirectory}
''
+ (
  if isDarwin then
    ''
      webkit_base_dir="$home_dir/Library/WebKit/com.spikehd.dorion/WebsiteData/Default"
      if [[ -d "$webkit_base_dir" ]]; then
        ${setupWebKit}
      fi
    ''
  else
    ''
      profile=${lib.strings.escapeShellArg dorionProfile}
      cache_root="''${XDG_CACHE_HOME:-$home_dir/.cache}"
      data_root="''${XDG_DATA_HOME:-$home_dir/.local/share}"
      webkit_base_dir="$data_root/dorion/profiles/$profile/webdata/localstorage"
      # Auto-clear removes the profile cache on exit, but leaves the CEF root
      if [[ -d "$webkit_base_dir" && ! -d "$cache_root/com.spikehd.dorion/cef" ]]; then
        ${setupWebKit}
      else
        ${setupCef}
      fi
    ''
)
