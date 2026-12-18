{ pkgs }:

pkgs.runCommand "discord-linux-scripts-check"
  {
    nativeBuildInputs = [
      pkgs.jq
      pkgs.flock
      pkgs.findutils
    ];
  }
  ''
    set -o errexit -o nounset -o pipefail

    check_staged_voice() {
      local staged="$1/discord_voice/index.js"
      cmp "$store/discord_voice/index.js" "$staged"
      test ! -L "$staged"
      test -w "$staged"
    }
    store="$PWD/store-modules"
    export DISCORD_CONFIG_DIR_NAME=discord
    export DISCORD_VERSION=1.0.0
    export DISCORD_STAGED_MODULES="discord_desktop_core discord_krisp discord_voice"
    export DISCORD_INSTALLED_MODULES_JSON='{"discord_desktop_core":{"installedVersion":1},"discord_krisp":{"installedVersion":1},"discord_voice":{"installedVersion":1}}'

    mkdir --parents "$store/discord_desktop_core" "$store/discord_krisp" "$store/discord_voice"
    printf 'store core\n' > "$store/discord_desktop_core/index.js"
    printf 'store krisp\n' > "$store/discord_krisp/index.js"
    ln -s ${pkgs.writeText "voice-index.js" "store voice\n"} "$store/discord_voice/index.js"

    export DISCORD_STAGE_PLATFORM=linux
    export DISCORD_USER_DATA_DIR="$PWD/linux-user-data"
    linux_config="$DISCORD_USER_DATA_DIR/discord"
    linux_modules="$linux_config/1.0.0/modules"
    mkdir --parents "$linux_modules/discord_old" "$linux_modules/discord_krisp"
    printf 'old\n' > "$linux_modules/discord_old/index.js"
    ln -s "$PWD/removed-store-path" "$linux_modules/discord_removed"
    mkdir "$linux_modules/pending"
    touch "$linux_modules/pending/discord_removed-2.zip" "$linux_modules/pending/discord_voice-2.zip"
    printf 'obsolete krisp\n' > "$linux_modules/discord_krisp/module.node"
    mkdir -p "$linux_modules/discord_voice" "$linux_config/0.9.9/modules/discord_utils"
    printf 'my profile\n' > "$linux_modules/discord_voice/custom.sofa"
    printf 'old dump\n' > "$linux_config/0.9.9/modules/discord_utils/voice.dmp"
    printf '{"KEEP":true}\n' > "$linux_config/settings.json"
    chmod 640 "$linux_config/settings.json"

    bash ${../modules/stage.sh} "$store"

    for module in discord_desktop_core discord_voice; do
      test ! -L "$linux_modules/$module"
      test -d "$linux_modules/$module"
    done
    grep --fixed-strings --line-regexp 'store core' "$linux_modules/discord_desktop_core/index.js"
    test ! -e "$linux_modules/discord_old"
    check_staged_voice "$linux_modules"
    test ! -L "$linux_modules/discord_removed"
    test ! -e "$linux_modules/pending/discord_removed-2.zip"
    test -f "$linux_modules/pending/discord_voice-2.zip"
    test ! -L "$linux_modules/discord_krisp"
    grep -Fx 'store krisp' "$linux_modules/discord_krisp/index.js"
    test -w "$linux_modules/discord_krisp/index.js"
    test ! -e "$linux_modules/discord_krisp/module.node"
    jq --exit-status '.discord_voice.installedVersion == 1 and .discord_krisp.installedVersion == 1' \
      "$linux_modules/installed.json"
    jq --exit-status '. == {"KEEP":true}' "$linux_config/settings.json"
    test "$(stat -c %a "$linux_config/settings.json")" = 640
    grep -Fx 'my profile' "$linux_config/module_data/discord_voice/custom.sofa"
    grep -Fx 'old dump' "$linux_config/module_data/discord_utils/voice.dmp"

    # A hard link distinguishes reuse from replacement even on a fast filesystem
    ln "$linux_modules/discord_voice/index.js" unchanged
    printf '{bad settings' > writable
    ln -sf "$PWD/writable" "$linux_config/settings.json"
    bash ${../modules/stage.sh} "$store"
    test "$linux_config/settings.json" -ef writable
    grep -Fx '{bad settings' writable
    test "$linux_modules/discord_voice/index.js" -ef unchanged

    managed_settings=${pkgs.writeText "managed-settings.json" ''{"KEEP":"declarative"}''}
    ln -sf "$managed_settings" "$linux_config/settings.json"
    printf 'locally modified\n' > "$linux_modules/discord_voice/index.js"
    bash ${../modules/stage.sh} "$store"
    test "$linux_config/settings.json" -ef "$managed_settings"
    check_staged_voice "$linux_modules"
    rm "$linux_modules/discord_voice/index.js"
    bash ${../modules/stage.sh} "$store"
    check_staged_voice "$linux_modules"

    cp -r "$store" "$PWD/new-store"
    store="$PWD/new-store"
    printf 'patched core\n' > "$store/discord_desktop_core/index.js"
    bash ${../modules/stage.sh} "$store" &
    first=$!
    bash ${../modules/stage.sh} "$store" &
    second=$!
    wait "$first"
    wait "$second"
    grep -Fx 'patched core' "$linux_modules/discord_desktop_core/index.js"
    jq -e '.discord_krisp.installedVersion == 1' "$linux_modules/installed.json"
    check_staged_voice "$linux_modules"
    printf 'store core\n' > "$store/discord_desktop_core/index.js"

    export DISCORD_STAGE_PLATFORM=darwin
    export DISCORD_USER_DATA_DIR="$PWD/darwin-user-data"
    darwin_config="$DISCORD_USER_DATA_DIR/discord"
    darwin_modules="$darwin_config/1.0.0/modules"
    darwin_module_data="$darwin_config/module_data"
    mkdir --parents \
      "$darwin_modules/discord_old" \
      "$darwin_modules/discord_krisp" \
      "$darwin_module_data/discord_old" \
      "$darwin_module_data/discord_voice" \
      "$darwin_module_data/discord_krisp"
    printf 'spatial audio profile\n' > "$darwin_module_data/discord_voice/custom.sofa"
    mkdir "$darwin_modules/discord_voice"
    printf 'older profile\n' > "$darwin_modules/discord_voice/custom.sofa"
    printf 'old module\n' > "$darwin_modules/discord_voice/index.js"
    printf 'user data\n' > "$darwin_module_data/discord_old/state"
    printf 'writable krisp\n' > "$darwin_modules/discord_krisp/module.node"
    printf 'writable krisp data\n' > "$darwin_module_data/discord_krisp/module.node"
    printf '{"KEEP":true}\n' > "$darwin_config/settings.json"

    bash ${../modules/stage.sh} "$store"

    for module in discord_desktop_core discord_voice; do
      test ! -L "$darwin_modules/$module"
      test -d "$darwin_modules/$module"
    done
    grep --fixed-strings --line-regexp 'store core' "$darwin_modules/discord_desktop_core/index.js"
    check_staged_voice "$darwin_modules"
    test ! -e "$darwin_modules/discord_old"
    test ! -e "$darwin_module_data/discord_desktop_core"
    test ! -e "$darwin_module_data/discord_voice/index.js"
    grep -Fx 'spatial audio profile' "$darwin_module_data/discord_voice/custom.sofa"
    grep -Fx 'user data' "$darwin_module_data/discord_old/state"
    test ! -L "$darwin_modules/discord_krisp"
    test ! -L "$darwin_module_data/discord_krisp"
    grep -Fx 'older profile' "$darwin_module_data/discord_voice"/legacy-*/custom.sofa
    grep -Fx 'store krisp' "$darwin_modules/discord_krisp/index.js"
    grep --fixed-strings --line-regexp 'writable krisp data' "$darwin_module_data/discord_krisp/module.node"
    jq --exit-status '.discord_voice.installedVersion == 1' "$darwin_modules/installed.json"
    jq --exit-status '. == {"KEEP":true}' "$darwin_config/settings.json"
    rm "$darwin_config/settings.json"
    bash ${../modules/stage.sh} "$store"
    test ! -e "$darwin_config/settings.json"

    touch "$out"
  ''
