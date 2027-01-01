#!/usr/bin/env nix-shell
#! nix-shell -i bash -p bash coreutils gnugrep
# shellcheck shell=bash

set -o errexit -o nounset -o pipefail

case "${EXPECTED_SYSTEM:-}" in
# Overlap independent signing and launcher builds within the two-core budget
*-darwin) exec nix --max-jobs 2 --cores 1 "$@" ;;
aarch64-linux)
  # Only the flake checks run competing emulated Phoenix guests
  if [[ $1 == flake && $2 == check ]]; then
    set -- "$@" --max-jobs 1
  fi
  ;;
*) exec nix "$@" ;;
esac

# Without KVM the guest can miss the driver's fixed shell handshake deadline
log=$(mktemp)
trap 'rm -f "$log"' EXIT
if nix "$@" 2>&1 | tee "$log"; then
  exit 0
else
  status=("${PIPESTATUS[@]}")
fi

if ((status[1] != 0)); then
  exit "${status[1]}"
fi
if [[ ${status[0]} == 1 ]] &&
  grep -Fxq 'vm-test-run-discord-phoenix-launch> RuntimeError: Shell did not start in time' "$log" &&
  grep -Eq "^error: Cannot build '/nix/store/[a-z0-9]+-vm-test-run-discord-phoenix-launch.drv'" "$log"; then
  echo '::warning::Phoenix VM shell timed out under ARM emulation; retrying once'
  nix "$@"
else
  exit "${status[0]}"
fi
