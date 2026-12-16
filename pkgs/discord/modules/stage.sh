#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

store_modules=$1

if [[ "${DISCORD_STAGE_PLATFORM:?}" = darwin ]]; then
  config_base=${DISCORD_USER_DATA_DIR:-$HOME/Library/Application Support}
  config_dir="$config_base/${DISCORD_CONFIG_DIR_NAME:?}"
else
  config_base=${DISCORD_USER_DATA_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}}
  config_dir="$config_base/${DISCORD_CONFIG_DIR_NAME:?}"
fi

modules_dir="$config_dir/${DISCORD_VERSION:?}/modules"
staged_modules=" ${DISCORD_STAGED_MODULES:-} "

remove_module() {
  if [[ -L "$1" ]]; then
    rm "$1"
  elif [[ -e "$1" ]]; then
    chmod --recursive u+w "$1" 2>/dev/null || true
    rm --recursive --force "$1"
  fi
}

replace_module() {
  remove_module "$2"
  # Discord's native loader rejects modules resolving outside registered roots
  # Dereference store symlinks so every staged file stays inside the profile
  cp --recursive --dereference "$1" "$2"
  chmod --recursive u+w "$2"
}

prune_unstaged_modules() {
  local path
  local module

  for path in "$modules_dir"/discord_*; do
    # Removed store paths can leave dangling links that still need pruning
    [[ -e "$path" || -L "$path" ]] || continue
    module=${path##*/}
    case "$staged_modules" in
    *" $module "*) ;;
    *)
      remove_module "$path"
      rm --force "$modules_dir/pending/$module"-*.zip 2>/dev/null || true
      ;;
    esac
  done
}

# module_data holds persistent user files, including spatial audio profiles
mkdir --parents "$modules_dir"

settings_file="$config_dir/settings.json"
if [[ -f "$settings_file" ]]; then
  # Leave declaratively managed, read-only settings and their symlinks intact
  if [[ -w "$settings_file" ]]; then
    (
      settings_tmp=$(mktemp "$settings_file.XXXXXX")
      trap 'rm --force "$settings_tmp"' EXIT
      jq ". + ${DISCORD_DISABLED_UPDATE_SETTINGS_JSON:?}" "$settings_file" >"$settings_tmp"
      # Replacing settings must not broaden access to private user configuration
      chmod --reference="$settings_file" "$settings_tmp"
      mv "$settings_tmp" "$settings_file"
    )
  fi
else
  printf '%s\n' "${DISCORD_DISABLED_UPDATE_SETTINGS_JSON:?}" >"$settings_file"
fi

prune_unstaged_modules
for module in ${DISCORD_STAGED_MODULES:-}; do
  # The Krisp deployer owns this writable module and its repair watcher
  # Keep it in the manifest and prune allow-list without staging it here
  [[ "$module" != discord_krisp ]] || continue
  replace_module "$store_modules/$module" "$modules_dir/$module"
done

printf '%s\n' "${DISCORD_INSTALLED_MODULES_JSON:?}" >"$modules_dir/installed.json.tmp"
mv "$modules_dir/installed.json.tmp" "$modules_dir/installed.json"
