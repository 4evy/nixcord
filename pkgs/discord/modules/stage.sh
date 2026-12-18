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

# Different host versions share module_data. Lock the profile, not the version
mkdir --parents "$config_dir"
exec 9<"$config_dir"
flock 9
mkdir --parents "$modules_dir"

# Legacy OpenASAR mixed voice profiles and utility dumps with the binaries.
# Only migrate extra entries, never the packaged code or dependencies
migrate_data() {
  local version=$1 module source entry name target file
  [[ ! -L "$version" && ! -L "$version/modules" ]] || return 0
  for module in discord_voice discord_utils; do
    source="$version/modules/$module"
    [[ -d "$source" && ! -L "$source" ]] || continue
    for entry in "$source"/*; do
      [[ -e "$entry" && ! -L "$entry" ]] || continue
      name=${entry##*/}
      [[ ! -e "$store_modules/$module/$name" ]] || continue
      case "$name" in
      node_modules | *.js | *.node | *.so | *.so.* | *.dylib | *.tflite | manifest.json | package.json | gpu_encoder_helper) continue ;;
      esac
      target="$config_dir/module_data/$module"
      mkdir --parents "$target"
      file="$target/$name"
      # Keep the active profile and save conflicting legacy data alongside it
      if [[ -e "$file" || -L "$file" ]]; then
        file=$(mktemp --directory "$target/legacy-${version##*/}.XXXXXX")/$name
      fi
      cp --archive --no-target-directory "$entry" "$file"
    done
  done
}

marker="$modules_dir/.nixcord-source"
if [[ ! -f "$marker" ]]; then
  migrate_data "$config_dir/$DISCORD_VERSION"
  if [[ ! -e "$config_dir/.nixcord-migrated" ]]; then
    for version in "$config_dir"/[0-9]*.[0-9]*.[0-9]*; do
      [[ ${version##*/} =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && ${version##*/} != "$DISCORD_VERSION" ]] || continue
      migrate_data "$version"
    done
    touch "$config_dir/.nixcord-migrated"
  fi
fi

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

# The loader requires real files inside the registered root. A changed store
# path invalidates all copies, including same-version patch or mod changes
previous=
if [[ -f "$marker" && ! -L "$marker" ]]; then
  previous=$(<"$marker")
fi
work=$(mktemp --directory "$modules_dir/.stage.XXXXXX")
trap 'rm --recursive --force "$work"' EXIT
changed=false
for module in ${DISCORD_STAGED_MODULES:-}; do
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
