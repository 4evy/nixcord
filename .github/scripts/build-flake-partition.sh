#!/usr/bin/env nix-shell
#! nix-shell -i bash -p bash coreutils gnugrep jq
# shellcheck shell=bash

set -o errexit -o nounset -o pipefail

partition=$1
export EXPECTED_SYSTEM=$2
nix_args=(--option allow-import-from-derivation false)

# Both partitions select from the same list so new checks cannot fall through
targets=()
add_targets() {
  local output=$1 prefix=".#$1.$EXPECTED_SYSTEM" names name
  names=$(nix "${nix_args[@]}" eval --json "$prefix" --apply builtins.attrNames |
    jq -r --arg output "$output" --arg partition "$partition" '
      .[] | select($partition == "all" or $output == "packages" or
        (startswith("discord") == ($partition == "clients"))) | tojson')
  if [[ -n "$names" ]]; then
    while IFS= read -r name; do
      targets+=("$prefix.$name")
    done <<<"$names"
  fi
}

build_targets() {
  if ((${#targets[@]} == 0)); then
    echo "No targets in the $partition partition on $EXPECTED_SYSTEM" >&2
    exit 1
  fi
  bash .github/scripts/run-nix-build.sh "${nix_args[@]}" build --no-link --print-build-logs "${targets[@]}"
}

case "$partition" in
modules) nix "${nix_args[@]}" flake check --no-build ;;
all)
  nix "${nix_args[@]}" flake check --no-build
  add_targets packages
  ;;
clients)
  add_targets packages
  if [[ "$EXPECTED_SYSTEM" == aarch64-linux ]]; then
    # Compile packages in parallel before serializing the emulated Phoenix VMs
    build_targets
    targets=()
    nix_args+=(--max-jobs 1)
  fi
  ;;
*)
  echo "Unknown partition: $partition" >&2
  exit 1
  ;;
esac
add_targets checks
build_targets
