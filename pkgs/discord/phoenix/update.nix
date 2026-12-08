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
      local system=$1 platform=$2 arch=$3
      curl --fail --silent --show-error --max-time 30 --get \
        --data-urlencode channel=development --data-urlencode "platform=$platform" \
        --data-urlencode "arch=$arch" https://updates.discord.com/distributions/phoenix/manifests/latest |
        jq -e --arg system "$system" --arg target "$platform/$arch" '
          if .required_modules == [] then .full
          else error("\($system): standalone host cannot supply required_modules=\(.required_modules)")
          end
          | (.host_version | map(tostring) | join(".")) as $version
          | select($version | test("^[0-9]+(\\.[0-9]+)+$"))
          | select(.url == "https://development.dl2.discordapp.net/distro/phoenix/development/\($target)/\($version)/full.distro")
          | select(.package_sha256 | test("^[0-9a-f]{64}$"))
          | {($system): {version: $version, url, hash: ("sha256:" + .package_sha256)}}'
    }
    fetch aarch64-darwin osx arm64 > "$work/aarch64-darwin.json"
    fetch aarch64-linux linux arm64 > "$work/aarch64-linux.json"
    fetch x86_64-linux linux x64 > "$work/x86_64-linux.json"
    jq -s 'add' "$work"/*.json > "$work/sources.json"
    mv -- "$work/sources.json" "$sources"
  '';
}
