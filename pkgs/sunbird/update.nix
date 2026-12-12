{
  lib,
  cacert,
  coreutils,
  curl,
  gnutar,
  gzip,
  jq,
  nix,
  writeShellApplication,
  updateSource,
}:
writeShellApplication {
  name = "update-sunbird";
  runtimeInputs = [
    coreutils
    curl
    gnutar
    gzip
    jq
    nix
  ];
  runtimeEnv.SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";
  text = ''
    dir=pkgs/sunbird
    work=$(mktemp -d "$dir/.update.XXXXXX")
    trap 'rm -rf -- "$work"' EXIT

    # nix-update edits default.nix in place before we can evaluate the new src
    mkdir "$work/original"
    cp -p "$dir"/{default.nix,phoenix-sources.json,runtime-version,plugin-catalog.json} "$work/original/"
    cleanup() {
      if (( $? != 0 )); then
        mv -t "$dir" "$work/original/"*
      fi
      rm -rf -- "$work"
    }
    trap cleanup EXIT
    ${lib.escapeShellArgs updateSource}

    # Keep the optional host paired with the build this Sunbird revision tested
    src=$(nix build --no-link --print-out-paths .#sunbird.src)
    jq -esS '
      if length != 1 then error("Expected one Sunbird desktop manifest") end
      | .[0].distros as $d | {
        "aarch64-darwin": $d["macos-aarch64"],
        "aarch64-linux": $d["linux-aarch64"],
        "x86_64-linux": $d["linux-x86_64"]
      } | with_entries(
        if (.value.version | test("\\A[0-9]+(\\.[0-9]+)+\\z"))
          and (.value.url | test("\\Ahttps://[^[:space:]]+\\z"))
          and (.value.sha256 | test("\\A[0-9a-f]{64}\\z"))
        then .value |= {version, url, hash: ("sha256:" + .sha256)}
        else error("Invalid Sunbird desktop pin for \(.key)") end)
    ' "$src/web/discord.json" > "$work/phoenix-sources.json"

    rev=$(nix eval --raw .#sunbird.src.rev)
    api=https://api.github.com/repos/sunbird-tools/sunbird
    headers=()
    if [[ -n "''${GITHUB_TOKEN:-}" ]]; then
      headers=(--variable %GITHUB_TOKEN --expand-header 'Authorization: Bearer {{GITHUB_TOKEN}}')
    fi
    curl --disable --fail --silent --show-error --parallel --fail-early \
      --retry 2 --retry-max-time 60 --max-time 30 "''${headers[@]}" \
      --output "$work/commit" "$api/commits/$rev" \
      --output "$work/release" "$api/releases/latest"

    # Sunbird compares runtime versions by commit time, not the release tag
    jq -ers --arg rev "$rev" '
      if length != 1 or .[0].sha != $rev then error("Expected Sunbird commit \($rev)") end
      | (.[0].commit.committer.date | fromdateiso8601 | strftime("%Y.%m.%d.%H%M")) + "-" + $rev[:9]
    ' "$work/commit" > "$work/runtime-version"

    # Pin a tagged archive, not the rolling assets.sunbird.tools catalog
    release=$(jq -ers '
      if length != 1 then error("Expected one Sunbird release") end
      | .[0] | .tag_name as $tag
      | if $tag | test("\\Av[0-9]+\\.[0-9]+\\.[0-9]+\\z") | not
        then error("Invalid Sunbird release tag") end
      | [.assets[] | select(.name == "site.tar.gz") | .digest]
      | if length != 1 or (.[0] | test("\\Asha256:[0-9a-f]{64}\\z") | not)
        then error("Expected one site.tar.gz with a SHA-256 digest") end
      | [$tag[1:], .[0]] | @tsv
    ' "$work/release")
    IFS=$'\t' read -r version digest <<<"$release"
    catalog=$dir/plugin-catalog.json
    hash=$(nix hash convert --hash-algo sha256 --to sri "$digest")
    if ! jq -es --arg version "$version" --arg hash "$hash" \
      'length == 1 and .[0].version == $version and .[0].hash == $hash' "$catalog" >/dev/null; then
      archive=$(nix store prefetch-file --json --expected-hash "$hash" \
        "https://github.com/sunbird-tools/sunbird/releases/download/v$version/site.tar.gz")
      tar -xOf "$(jq -er .storePath <<<"$archive")" plugins/index.json |
        jq -esS --arg version "$version" --arg hash "$hash" '
          if length != 1 or (.[0] | type != "array") then error("Invalid plugin index") end
          | .[0] | {version: $version, hash: $hash, plugins: (
            map(
              select(.name | test("\\A[A-Za-z0-9_-]+\\z"))
              | select(.format == null or .format == "js" or .format == "wasm")
              | ([(.platform // [])] | flatten | map(select(
                  test("\\A(desktop|linux(-(x86(_64)?|arm(64)?|aarch64))?|macos(-(arm(64)?|aarch64))?)\\z")
                ))) as $platforms
              | select(.platform == null or ($platforms | length > 0))
              | {key: .name, value: {
                  format: (.format // "js"),
                  description: (.description // ""),
                  platforms: $platforms
                }}
            )
            | if length != (unique_by(.key) | length) then error("Duplicate plugin name") end
            | from_entries
          )}
          | if .plugins == {} then error("Empty plugin catalog") end
        ' > "$work/plugin-catalog.json"
      mv "$work/plugin-catalog.json" "$catalog"
    fi
    mv -t "$dir" "$work/phoenix-sources.json" "$work/runtime-version"
  '';
}
