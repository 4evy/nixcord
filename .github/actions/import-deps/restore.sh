#!/usr/bin/env nix-shell
#! nix-shell -i bash -p bash coreutils gh gnugrep jq nix
# shellcheck shell=bash

set -o errexit -o nounset -o pipefail

cache="$RUNNER_TEMP/nix-deps"
system=$(nix eval --impure --raw --expr builtins.currentSystem)

# A global GitHub substituter probes every uncached derivation, including
# nixpkgs and non-redistributable clients. Fetch only complete release pairs
assets=$(nix eval --json ".#packages.$system" --apply '
  p: builtins.map (d: d.outPath) (builtins.attrValues p ++ [ p.sunbird.expiryPatcher ])
' | jq -r --slurpfile published "$cache/uploaded.json" --rawfile remote "$cache/remote" '
  ($published[0] | INDEX(.)) as $available |
  (
    (.[] | split("/")[-1] | split("-")[0] | ["pkg-\(.).nar.zst", "\(.).narinfo"]),
    ($remote | split("\n")[] | select(length > 0) | split("/")[-1] |
      ["\(.).nar.zst", "\(split("-")[0]).narinfo"])
  ) | select(all(.[]; $available[.] != null)) | .[]
')
if [[ -n "$assets" ]]; then
  patterns=()
  while IFS= read -r asset; do
    patterns+=(--pattern "$asset")
  done <<<"$assets"
  # A failed download must not expose a partial archive to Nix
  incoming=$(mktemp -d "$RUNNER_TEMP/release.XXXXXXXX")
  if gh release download nix-cache --repo "$GITHUB_REPOSITORY" \
    --dir "$incoming" "${patterns[@]}"; then
    mv "$incoming"/* "$cache/"
  else
    echo "::warning::Release cache incomplete, falling back to normal builds"
  fi
fi

# Let Nix verify signatures and fixed-output hashes before using each path
printf 'StoreDir: /nix/store\n' >"$cache/nix-cache-info"
{
  grep '^extra-trusted-public-keys =' nix/cache.conf
  echo "extra-substituters = file://$cache?priority=20"
} >"$RUNNER_TEMP/prepared.conf"
