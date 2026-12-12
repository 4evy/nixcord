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
    fetch() {
      local system=$1 platform=$2 arch=$3 channel=$4
      local key="$system-$channel"
      curl --fail --silent --show-error --retry 2 --max-time 30 --get \
        --data-urlencode "channel=$channel" --data-urlencode "platform=$platform" \
        --data-urlencode "arch=$arch" https://updates.discord.com/distributions/phoenix/manifests/latest \
        --output "$work/manifest"
      jq -e --arg key "$key" \
        --arg source "https://$channel.dl2.discordapp.net/distro/phoenix/$channel/$platform/$arch" '
        if .required_modules == [] then .full
        else error("\($key): standalone host cannot supply required_modules=\(.required_modules)")
        end
        | (.host_version | map(tostring) | join(".")) as $version
        | select($version | test("^[0-9]+(\\.[0-9]+)+$"))
        | select(.url == "\($source)/\($version)/full.distro")
        | select(.package_sha256 | test("^[0-9a-f]{64}$"))
        | {($key): {version: $version, url, hash: ("sha256:" + .package_sha256)}}' \
        "$work/manifest" > "$work/$key.json" || {
        echo "Invalid Phoenix manifest for $key" >&2
        return 1
      }
    }
    for channel in canary development ptb stable; do
      fetch aarch64-darwin osx arm64 "$channel"
      fetch x86_64-linux linux x64 "$channel"
    done
    fetch aarch64-linux linux arm64 development
    jq -s 'add' "$work"/*.json > "$work/sources.json"
    mv -- "$work/sources.json" "$sources"
  '';
}
