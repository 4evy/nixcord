{
  writeShellApplication,
  cacert,
  coreutils,
  curl,
  jq,
}:
writeShellApplication {
  name = "discord-phoenix-update";
  runtimeInputs = [
    coreutils
    curl
    jq
  ];
  runtimeEnv.SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";
  text = ''
    sources=''${SOURCES_JSON:-pkgs/discord/phoenix/sources.json}
    work=$(mktemp -d "''${sources}.XXXXXX")
    trap 'rm -rf -- "$work"' EXIT
    endpoint=https://updates.discord.com/distributions/phoenix/manifests/latest
    declare -A pending paths
    published=
    if [[ -f "$sources" ]]; then
      published=$(jq -er 'keys | join(" ")' "$sources")
    fi
    queue() {
      local system=$1 platform=$2 arch=$3 channel=$4
      local key="$system-$channel"
      pending[$key]="$endpoint?channel=$channel&platform=$platform&arch=$arch"
      paths[$key]="distro/phoenix/$channel/$platform/$arch"
    }
    for channel in canary development ptb stable; do
      queue aarch64-darwin osx arm64 "$channel"
      queue x86_64-linux linux x64 "$channel"
      queue aarch64-linux linux arm64 "$channel"
    done

    validate() {
      local key=$1
      jq -es --arg key "$key" --arg channel "''${key##*-}" --arg path "''${paths[$key]}" '
        if length != 1 then error("\($key): expected one manifest")
        elif .[0].required_modules == [] then .[0].full
        else error("\($key): standalone host cannot supply required_modules=\(.[0].required_modules)")
        end
        | if (.host_version | type == "array" and length >= 2 and
            all(.[]; type == "number" and . >= 0 and . == floor) | not)
          then error("\($key): invalid host_version=\(.host_version)") end
        | (.host_version | join(".")) as $version
        | "\($path)/\($version)/full.distro" as $file
        | "https://\($channel).dl2.discordapp.net/\($file)" as $url
        | if .url != $url and .url != "https://dl.discordapp.net/\($file)"
          then error("\($key): unexpected download URL for \($version)") end
        | if (.package_sha256 | type == "string" and test("\\A[0-9a-f]{64}\\z") | not)
          then error("\($key): invalid package_sha256") end
        | {($key): {$version, $url, hash: ("sha256:" + .package_sha256)}}' \
        "$work/$key" > "$work/$key.json"
    }

    # Retry only failed transfers or invalid manifests, not unpublished tracks
    for attempt in 1 2 3; do
      downloads=()
      for key in "''${!pending[@]}"; do
        downloads+=(--output "$work/$key" "''${pending[$key]}")
      done
      # Parallel curl's exit status describes only the last transfer
      curl --disable --silent --show-error --parallel --parallel-max 4 --max-time 30 \
        --write-out '%{exitcode} %{response_code} %{filename_effective}\n' \
        "''${downloads[@]}" > "$work/responses" || echo "Phoenix download failed" >&2

      while read -r result status file; do
        [[ $result == 0 ]] || continue
        key=''${file##*/}
        # Discord returns this specific 500 for unpublished ARM64 tracks.
        # Once pinned, a missing manifest is a failure, never a removal
        if [[ $status == 500 && $key == aarch64-linux-* && $key != aarch64-linux-development &&
              " $published " != *" $key "* && $(<"$file") == "could not build manifest" ]]; then
          echo "Not published: $key" >&2
        elif [[ $status != 200 ]]; then
          echo "$key: HTTP $status" >&2
          continue
        elif ! validate "$key"; then
          continue
        fi
        unset 'pending[$key]'
      done < "$work/responses"
      (( ''${#pending[@]} )) || break
      if (( attempt == 3 )); then
        echo "Invalid Phoenix manifests: ''${!pending[*]}" >&2
        exit 1
      fi
      echo "Retrying Phoenix manifests: ''${!pending[*]}" >&2
      sleep "$attempt"
    done
    jq -es 'add' "$work"/*.json > "$work/sources.json"
    mv -- "$work/sources.json" "$sources"
  '';
}
