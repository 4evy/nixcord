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
    downloads=()
    declare -A source
    queue() {
      local system=$1 platform=$2 arch=$3 channel=$4
      local key="$system-$channel"
      downloads+=(--output "$work/$key" "$endpoint?channel=$channel&platform=$platform&arch=$arch")
      source[$key]="https://$channel.dl2.discordapp.net/distro/phoenix/$channel/$platform/$arch"
    }
    for channel in canary development ptb stable; do
      queue aarch64-darwin osx arm64 "$channel"
      queue x86_64-linux linux x64 "$channel"
    done
    queue aarch64-linux linux arm64 development

    curl --disable --fail --silent --show-error --parallel --parallel-max 4 --fail-early \
      --retry 2 --retry-max-time 60 --max-time 30 "''${downloads[@]}"

    for key in "''${!source[@]}"; do
      jq -es --arg key "$key" --arg source "''${source[$key]}" '
        if length != 1 then error("\($key): expected one manifest")
        elif .[0].required_modules == [] then .[0].full
        else error("\($key): standalone host cannot supply required_modules=\(.[0].required_modules)")
        end
        | select(.host_version | type == "array" and length >= 2 and
            all(.[]; type == "number" and . >= 0 and . == floor))
        | (.host_version | join(".")) as $version
        | select(.url == "\($source)/\($version)/full.distro")
        | select(.package_sha256 | test("\\A[0-9a-f]{64}\\z"))
        | {($key): {version: $version, url, hash: ("sha256:" + .package_sha256)}}' \
        "$work/$key" > "$work/$key.json" || {
        echo "Invalid Phoenix manifest for $key" >&2
        exit 1
      }
    done
    jq -es 'add' "$work"/*.json > "$work/sources.json"
    mv -- "$work/sources.json" "$sources"
  '';
}
