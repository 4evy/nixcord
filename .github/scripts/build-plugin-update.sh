#!/usr/bin/env nix-shell
#! nix-shell -i bash -p bash gitMinimal
# shellcheck shell=bash

set -o errexit -o nounset -o pipefail

packages=(.#equicord .#vencord .#moonlight .#goofcord)
if [[ "$EXPECTED_SYSTEM" != "aarch64-linux" ]] &&
  ! git diff --quiet HEAD -- pkgs/equicord/phoenix.nix; then
  packages+=(.#equicord-phoenix)
fi
# Sunbird also supplies the expiry patcher used by standalone Phoenix
if ! git diff --quiet HEAD -- pkgs/sunbird/default.nix; then
  channels=(stable ptb canary development)
  if [[ "$EXPECTED_SYSTEM" == "aarch64-linux" ]]; then
    channels=(development)
  fi
  for channel in "${channels[@]}"; do
    packages+=(".#discord-phoenix-$channel-patched.tests.desktop")
  done
fi
if [[ "$EXPECTED_SYSTEM" == "aarch64-darwin" ]]; then
  packages+=(.#docs)
fi
bash .github/scripts/run-nix-build.sh build --no-link --print-build-logs "${packages[@]}"
