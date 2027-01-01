#!/usr/bin/env nix-shell
#! nix-shell -i bash -p bash cacert coreutils curl jq
# shellcheck shell=bash

set -o errexit -o nounset -o pipefail

sources=${SOURCES_JSON:-pkgs/discord/sources/sources.json}
branches=${DISCORD_BRANCHES:-}
branches=${branches//[[:space:]]/}
IFS=, read -r -a branches <<<"${branches:-stable,ptb,canary,development}"
for branch in "${branches[@]}"; do
  case "$branch" in
  stable | ptb | canary | development | '') ;;
  *)
    echo "Unknown Discord branch: $branch" >&2
    exit 1
    ;;
  esac
done

# Keep the working file beside the destination so the final rename is atomic
mkdir --parents "$(dirname "$sources")"
work=$(mktemp --directory "${sources}.XXXXXX")
trap 'rm --recursive --force -- "$work"' EXIT
previous=$sources
if [[ ! -f "$previous" ]]; then
  previous=$work/empty.json
  echo '{}' >"$previous"
fi

manifests=()
for platform in linux osx; do
  for branch in "${branches[@]}"; do
    [[ -n "$branch" ]] || continue
    key=$platform-$branch
    echo "Fetching $key..."
    curl --disable --fail --silent --show-error --retry 2 --retry-max-time 60 --max-time 30 \
      --user-agent Discord-Updater/1 --get \
      --data-urlencode "channel=$branch" \
      --data-urlencode "platform=$platform" --data-urlencode arch=x64 \
      https://updates.discord.com/distributions/app/manifests/latest \
      >"$work/$key.json"
    manifests+=(--slurpfile "$key" "$work/$key.json")
  done
done

if ((${#manifests[@]} == 0)); then
  echo "No Discord branches selected" >&2
  exit 1
fi

jq -esS "${manifests[@]}" '
  def natural: type == "number" and . >= 0 and . == floor;
  def ref($key):
    if (.url | test("\\Ahttps://[^[:space:]]+\\z"))
      and (.package_sha256 | test("\\A[0-9a-f]{64}\\z"))
    then
      # Discord alternates between two CDN aliases for identical archives
      ($key | split("-")[1]) as $channel
      | .url |= sub("^https://dl\\.discordapp\\.net/distro/app/"; "https://\($channel).dl2.discordapp.net/distro/app/")
      | {url, hash: ("sha256:" + .package_sha256)}
    else error("\($key): invalid download") end;
  def pin($key):
    if length != 1 then error("\($key): expected one manifest") end
    | .[0]
    | .full.host_version as $host
    | if ($host | type == "array" and length >= 2 and all(.[]; natural))
        and (.modules | type == "object" and length > 0)
        and (.modules | keys | all(test("\\Adiscord_[a-z0-9_]+\\z")))
      then
        ((.required_modules // []) - (.modules | keys)) as $missing
        | if $missing != [] then error("\($key): missing required modules \($missing)") end
        | {
          kind: "distro",
          version: ($host | join(".")),
          distro: (.full | ref($key)),
          modules: (.modules | map_values(.full |
            if has("host_version") and .host_version != $host then error("\($key): module host version mismatch")
            elif .module_version | natural then ref($key) + {version: .module_version}
            else error("\($key): invalid module version") end))
        }
      else error("\($key): invalid host version or modules") end;

  if length != 1 or (.[0] | type != "object") then error("Invalid sources file") end
  | reduce ($ARGS.named | keys[]) as $key (.[0];
      .[$key] = ($ARGS.named[$key] | pin($key))
      | del(.[$key + "-krisp"])
    )
' "$previous" >"$work/updated.json"
mv -- "$work/updated.json" "$sources"
echo "Wrote $sources"
