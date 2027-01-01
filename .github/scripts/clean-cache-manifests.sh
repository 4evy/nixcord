#!/usr/bin/env nix-shell
#! nix-shell -i bash -p bash gh jq
# shellcheck shell=bash

set -o errexit -o nounset -o pipefail

# Hestia normally prunes old manifests after uploading its new packs
# Make space first, even when there is too little left for that upload
# CACHE_VERSION from Mic92/hestia src/gha/twirp.rs scopes the m3 sequence
version=aa3f0c68abc7983158c10a1be8be9bbd7014211eee928dc266f9f0bb37e7be7a
endpoint="repos/$GITHUB_REPOSITORY/actions/caches"
plan=$(gh api --paginate --slurp "$endpoint?per_page=100" |
  jq -e --arg ref "$GITHUB_REF" --arg version "$version" '
    [.[].actions_caches[]] | unique_by(.id) as $entries |
    # Keep two generations and give in-flight readers an hour of grace
    [$entries[] | select(.ref == $ref and .version == $version and
      (.key | test("^m3#[1-9][0-9]*$")))] |
    sort_by(.key | ltrimstr("m3#") | tonumber) | .[:-2] |
    map(select((.created_at | sub("\\.[0-9]+Z$"; "Z") | fromdateiso8601?) < now - 3600)) |
    {
      used: ([$entries[].size_in_bytes] | add // 0),
      reclaimable: (map(.size_in_bytes) | add // 0),
      manifests: map({id, key})
    }')

jq -r '"Cache bytes used \(.used), reclaimable \(.reclaimable) in \(.manifests | length) manifests",
  .manifests[].key' <<<"$plan"
if [[ ${DRY_RUN:-true} == false ]]; then
  for id in $(jq -r '.manifests[].id' <<<"$plan"); do
    # GitHub can evict a cache between listing it and deleting it
    if ! response=$(gh api --method DELETE "$endpoint/$id"); then
      jq -e '.status == "404"' <<<"$response" >/dev/null
    fi
  done
fi

# Leave a GiB free for concurrent writers on the 10 GiB repository cache
if jq -e '.used - .reclaimable >= 9 * 1024 * 1024 * 1024' <<<"$plan" >/dev/null; then
  echo 'pressure=true' >>"$GITHUB_OUTPUT"
fi
