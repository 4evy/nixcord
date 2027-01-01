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
    work=$(mktemp -d -- "''${sources}.XXXXXX")
    trap 'rm -rf -- "$work"' EXIT
    endpoint=https://updates.discord.com/distributions/phoenix/manifests/latest
    declare -A pending paths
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

    published='[]'
    if [[ -f "$sources" ]]; then
      published=$(jq -ecs '
        if length != 1 or (.[0] | type != "object") then error("Invalid Phoenix sources") end
        | .[0] | keys
        | (. - $ARGS.positional) as $unknown
        | if $unknown != [] then error("Unexpected Phoenix sources: \($unknown)") end
      ' --args "''${!pending[@]}" < "$sources")
    fi

    # Retry only failed transfers or invalid manifests, not unpublished tracks
    for attempt in 1 2 3; do
      keys=("''${!pending[@]}")
      downloads=()
      for key in "''${keys[@]}"; do
        downloads+=(--output "$work/$key" "''${pending[$key]}")
      done
      # Parallel transfers finish out of order; curl reports the request index
      curl --disable --silent --show-error --parallel --parallel-max 4 --max-time 30 \
        --write-out '%{urlnum} %{exitcode} %{response_code}\n' \
        "''${downloads[@]}" > "$work/responses" || echo "Phoenix download failed" >&2

      while read -r index result status; do
        key=''${keys[index]}
        if [[ $result != 0 ]]; then
          echo "$key: curl exit $result" >&2
          continue
        fi
        # Discord returns this specific 500 for unpublished ARM64 tracks
        # Once pinned, a missing manifest is a failure, never a removal
        if [[ $status == 500 && $key == aarch64-linux-* && $key != aarch64-linux-development ]] &&
          jq -eRs --arg key "$key" --argjson published "$published" '
            . == "could not build manifest" and ($key | IN($published[]) | not)
          ' < "$work/$key" > /dev/null; then
          echo "Not published: $key" >&2
        elif [[ $status != 200 ]]; then
          echo "$key: HTTP $status" >&2
          continue
        elif ! jq -es --arg key "$key" --arg path "''${paths[$key]}" \
          -f ${./update.jq} -- "$work/$key" > "$work/$key.json"; then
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
    jq -es 'add' -- "$work"/*.json > "$work/sources.json"
    mv -- "$work/sources.json" "$sources"
  '';
}
