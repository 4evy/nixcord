#!/usr/bin/env nix-shell
#! nix-shell -i bash -p bash coreutils findutils flock
# shellcheck shell=bash

set -o errexit -o nounset -o pipefail

store_modules=$(realpath "$1")
if [[ "${DISCORD_STAGE_PLATFORM:?}" = darwin ]]; then
  config_base=${DISCORD_USER_DATA_DIR:-$HOME/Library/Application Support}
else
  config_base=${DISCORD_USER_DATA_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}}
fi
config_dir="$config_base/${DISCORD_CONFIG_DIR_NAME:?}"
modules_dir="$config_dir/${DISCORD_VERSION:?}/modules"
staged_modules=" ${DISCORD_STAGED_MODULES:-} "

# Serialize launches while replacing modules and their manifest
mkdir --parents "$config_dir"
exec 9<"$config_dir"
flock 9
mkdir --parents "$modules_dir"

marker="$modules_dir/.nixcord-source"

remove_module() {
  if [[ -L "$1" ]]; then
    rm "$1"
  elif [[ -e "$1" ]]; then
    chmod --recursive u+w "$1"
    rm --recursive --force "$1"
  fi
}

for path in "$modules_dir"/discord_*; do
  [[ -e "$path" || -L "$path" ]] || continue
  module=${path##*/}
  if [[ "$staged_modules" != *" $module "* ]]; then
    remove_module "$path"
    rm --force "$modules_dir/pending/$module"-*.zip
  fi
done

# Remove any staging directory left behind by a killed process
rm --recursive --force "$modules_dir"/.stage.*

# The loader requires real files inside the registered root. A changed store
# path invalidates all copies, including same-version patch or mod changes
previous=
if [[ -f "$marker" && ! -L "$marker" ]]; then
  previous=$(<"$marker")
fi
work=$(mktemp --directory "$modules_dir/.stage.XXXXXX")
trap 'rm --recursive --force "$work"' EXIT
changed=false
read -r -a modules <<<"${DISCORD_STAGED_MODULES:-}"
for module in "${modules[@]}"; do
  dest="$modules_dir/$module"
  if [[ "$previous" == "$store_modules" && -d "$dest" && ! -L "$dest" ]]; then
    # Directory timestamps also catch removed files. Never trust a new symlink
    dirty=$(find "$dest" \( -newer "$marker" -o -type l \) -print -quit)
    [[ -n "$dirty" ]] || continue
  fi
  cp --recursive --dereference "$store_modules/$module" "$work/$module"
  chmod --recursive u+w "$work/$module"
  remove_module "$dest"
  mv --no-target-directory "$work/$module" "$dest"
  changed=true
done

manifest="$modules_dir/installed.json"
if [[ ! -f "$manifest" || -L "$manifest" || $(<"$manifest") != "${DISCORD_INSTALLED_MODULES_JSON:?}" ]]; then
  printf '%s\n' "$DISCORD_INSTALLED_MODULES_JSON" >"$work/installed.json"
  mv --no-target-directory "$work/installed.json" "$manifest"
fi
if [[ "$changed" == true || "$previous" != "$store_modules" ]]; then
  printf '%s\n' "$store_modules" >"$work/source"
  mv --no-target-directory "$work/source" "$marker"
fi
