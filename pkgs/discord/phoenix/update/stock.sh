# shellcheck shell=bash

stage_phoenix_manifest() {
  local key=$1 path=$2 status=$3 body=$4 previous=$5
  # Only these unpublished tracks return this exact error; never drop a pin
  if [[ $status == 500 && $key == aarch64-linux-* && $key != aarch64-linux-development ]] &&
    jq -eRs '. == "could not build manifest"' -- "$body" >/dev/null &&
    jq -e --arg key "$key" 'has($key) | not' -- "$previous" >/dev/null; then
    printf 'Not published: %s\n' "$key" >&2
    printf '{}\n'
  elif [[ $status != 200 ]]; then
    printf '%s: HTTP %s\n' "$key" "$status" >&2
    return 1
  else
    jq -es --arg key "$key" --arg path "$path" -f "$PHOENIX_MANIFEST_FILTER" -- "$body"
  fi
}

prepare_phoenix_sources() {
  local previous=$1 work=$2
  local endpoint=https://updates.discord.com/distributions/phoenix/manifests/latest
  local channel system platform arch key attempt index result status extra
  local -a keys=() batch downloads pins=()
  local -A urls=() paths=() pending=()
  for channel in stable ptb canary development; do
    while read -r system platform arch; do
      key=$system-$channel
      keys+=("$key")
      urls[$key]="$endpoint?channel=$channel&platform=$platform&arch=$arch"
      paths[$key]=distro/phoenix/$channel/$platform/$arch
      pending[$key]=1
    done <<'SYSTEMS'
aarch64-darwin osx arm64
x86_64-linux linux x64
aarch64-linux linux arm64
SYSTEMS
  done

  jq -es '
    if length != 1 or (.[0] | type != "object") then error("Invalid Phoenix sources") end
    | .[0] | keys - $ARGS.positional
    | if length == 0 then true else error("Unexpected Phoenix sources: \(.)") end
  ' \
    --args "${keys[@]}" <"$previous" >/dev/null

  for attempt in 1 2 3; do
    batch=()
    downloads=()
    for key in "${keys[@]}"; do
      if [[ ${pending[$key]+yes} ]]; then
        batch+=("$key")
        downloads+=(--output "$work/$key.body" "${urls[$key]}")
      fi
    done

    # Completion order is arbitrary. Unreported requests stay pending
    curl --disable --silent --show-error --parallel --parallel-max 4 --max-time 30 \
      --write-out '%{urlnum} %{exitcode} %{response_code}\n' \
      "${downloads[@]}" >"$work/responses" || printf 'Phoenix download failed\n' >&2
    while read -r index result status extra; do
      if [[ ! $index =~ ^[0-9]{1,6}$ || ! $result =~ ^[0-9]+$ ||
        ! $status =~ ^[0-9]{3}$ || -n $extra ]] || ((10#$index >= ${#batch[@]})); then
        printf 'Invalid curl transfer status: %s %s %s %s\n' "$index" "$result" "$status" "$extra" >&2
        continue
      fi
      key=${batch[10#$index]}
      if [[ ! ${pending[$key]+yes} ]]; then
        continue
      fi
      if [[ $result != 0 ]]; then
        printf '%s: curl exit %s\n' "$key" "$result" >&2
      elif stage_phoenix_manifest "$key" "${paths[$key]}" "$status" "$work/$key.body" "$previous" >"$work/$key.pin"; then
        pins+=("$work/$key.pin")
        unset 'pending[$key]'
      fi
    done <"$work/responses"

    if ((${#pending[@]} == 0)); then
      jq -es 'add | to_entries | sort_by(.key) | from_entries' -- "$previous" "${pins[@]}"
      return
    fi
    if ((attempt < 3)); then
      printf 'Retrying Phoenix manifests: %s\n' "${!pending[*]}" >&2
      sleep "$attempt"
    fi
  done
  printf 'Invalid Phoenix manifests: %s\n' "${!pending[*]}" >&2
  return 1
}

publish_sources() {
  local candidate=$1 sources=$2
  if [[ -e "$sources" ]]; then
    if cmp --silent -- "$candidate" "$sources"; then
      printf 'Unchanged: %s\n' "$sources"
      return 0
    elif [[ $? != 1 ]]; then
      printf 'Cannot compare candidate with %s\n' "$sources" >&2
      return 1
    fi
    chmod --reference="$sources" -- "$candidate"
  fi
  mv --no-target-directory -- "$candidate" "$sources"
  printf 'Wrote %s\n' "$sources"
}

main() {
  local sources=${SOURCES_JSON:-pkgs/discord/phoenix/sources.json}
  local dir lock previous candidate
  dir=$(dirname -- "$sources")

  # Lock the directory, not the file whose inode we replace
  exec {lock}<"$dir"
  if ! flock --nonblock "$lock"; then
    printf 'Cannot lock %s for Phoenix update\n' "$dir" >&2
    return 1
  fi
  if [[ -L "$sources" || (-e "$sources" && ! -f "$sources") ]]; then
    printf 'Not a regular Phoenix sources file: %s\n' "$sources" >&2
    return 1
  fi

  # Stage next to the destination so publication is a single rename
  staging_dir=
  trap 'if [[ -n "$staging_dir" ]]; then rm --recursive --force -- "$staging_dir"; fi' EXIT
  trap 'exit 129' HUP
  trap 'exit 130' INT
  trap 'exit 143' TERM
  staging_dir=$(mktemp --directory -- "$dir/.phoenix-update.XXXXXX")
  previous=$sources
  candidate=$staging_dir/candidate.json
  if [[ ! -e "$previous" ]]; then
    previous=$staging_dir/empty.json
    printf '{}\n' >"$previous"
  fi
  prepare_phoenix_sources "$previous" "$staging_dir" >"$candidate"
  publish_sources "$candidate" "$sources"
}

main
