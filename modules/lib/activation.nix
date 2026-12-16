{
  lib,
  pkgs,
  cfg,
  mkVencordCfg,
  dorionVencordSettings ? mkVencordCfg (lib.attrsets.recursiveUpdate cfg.config cfg.extraConfig),
  wrapScript,
}:
let
  inherit (import ./discord.nix { inherit lib; })
    branchDirName
    disabledUpdateSettings
    getDiscordConfigDirs
    packageSupportsOverride
    ;

  inherit (cfg) homeDirectory xdgConfigHome;
  inherit (cfg.discord) electron;
  disabledUpdateSettingsJson = builtins.toJSON disabledUpdateSettings;
  coreutils = lib.meta.getExe' pkgs.coreutils;
  disabledUpdateSettingsJq = lib.strings.escapeShellArg ''
    if length == 1 and (.[0] | type) == "object" then
      .[0] + ${disabledUpdateSettingsJson}
    else
      error("expected one Discord settings object")
    end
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
  discordConfigBase =
    if
      (electron.appDataDir or null) != null
      || packageSupportsOverride (electron.package or { }) "appDataDir"
    then
      builtins.dirOf (toString electron.configDir)
    else
      "${homeDirectory}/Library/Application Support";
  discordModuleConfigDirs = lib.trivial.pipe branchDirName [
    builtins.attrValues
    (map (
      branch:
      "${if pkgs.stdenvNoCC.hostPlatform.isDarwin then discordConfigBase else xdgConfigHome}/${branch}"
    ))
  ];
  discordConfigDirs = getDiscordConfigDirs cfg;
in
{
  disableDiscordUpdates = wrapScript ''
    set -o errexit -o nounset -o pipefail
    ${coreutils "mkdir"} --parents -- ${
      lib.strings.escapeShellArgs ([ cfg.configDir ] ++ discordConfigDirs)
    }
    # Declarative settings already include the update flags
    ${lib.strings.optionalString ((electron.settings or { }) == { }) ''
      for config_dir in ${lib.strings.escapeShellArgs discordConfigDirs}; do
        settings="$config_dir/settings.json"
        [[ ! -L "$settings" ]] || continue
        [[ ! -e "$settings" || ( -f "$settings" && -w "$settings" ) ]] || continue
        (
          tmp=$(${coreutils "mktemp"} "$settings.XXXXXX")
          trap '${coreutils "rm"} --force -- "$tmp"' EXIT
          if [[ -f "$settings" ]]; then
            if ! ${lib.meta.getExe pkgs.jq} --slurp ${disabledUpdateSettingsJq} "$settings" > "$tmp"; then
              echo "Nixcord: leaving malformed settings unchanged at $settings" >&2
              exit 0
            fi
            ${coreutils "chmod"} --reference="$settings" "$tmp"
          else
            printf '%s\n' '${disabledUpdateSettingsJson}' > "$tmp"
          fi
          ${coreutils "mv"} --no-target-directory -- "$tmp" "$settings"
        )
      done
    ''}
  '';

  fixDiscordModules = wrapScript ''
    set -o errexit -o nounset -o pipefail

    for config_dir in ${lib.strings.escapeShellArgs discordModuleConfigDirs}; do
      [[ -d "$config_dir" ]] || continue
      (
        cd "$config_dir" || exit 0
        shopt -s nullglob dotglob
        versions=()
        for version in [0-9]*.[0-9]*.[0-9]*; do
          if [[ -d "$version" && ! -L "$version" && "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
            versions+=("$version")
          fi
        done
        (( ''${#versions[@]} >= 2 )) || exit 0
        mapfile -t versions < <(printf '%s\n' "''${versions[@]}" | ${coreutils "sort"} --version-sort)
        prev="''${versions[-2]}"
        curr="''${versions[-1]}"
        [[ -d "$prev/modules" && ! -L "$prev/modules" ]] || exit 0
        [[ ! -L "$curr/modules" && ( ! -e "$curr/modules" || -d "$curr/modules" ) ]] || exit 0

        # A pending download alone does not count as an installed module
        for entry in "$curr/modules/"*; do
          [[ "$entry" == "$curr/modules/pending" ]] || exit 0
        done
        echo "Copying Discord modules for ''${config_dir##*/} from $prev to $curr"
        ${coreutils "rm"} --recursive --force -- "$curr/modules/pending"
        ${coreutils "cp"} --archive --no-target-directory -- "$prev/modules" "$curr/modules"
      )
    done
  '';

  setupDorionVencordSettings = wrapScript ''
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
  '';
}
