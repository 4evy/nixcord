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
    cp -p "$dir"/{default.nix,phoenix-sources.json,runtime-version} "$work/original/"
    cleanup() {
      if (( $? != 0 )); then
        mv -t "$dir" "$work/original/"*
      fi
      rm -rf -- "$work"
    }
    trap cleanup EXIT
    ${lib.strings.escapeShellArgs updateSource}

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
    catalog=$dir/plugins/catalog.json
    hash=$(nix hash convert --hash-algo sha256 --to sri "$digest")
    site=$catalog
    if ! jq -es --arg version "$version" --arg hash "$hash" \
      'length == 1 and .[0].version == $version and .[0].hash == $hash' "$catalog" >/dev/null; then
      archive=$(nix store prefetch-file --json --expected-hash "$hash" \
        "https://github.com/sunbird-tools/sunbird/releases/download/v$version/site.tar.gz")
      site=$work/site.json
      tar -xOf "$(jq -er .storePath <<<"$archive")" plugins/index.json > "$site"
    fi

    # Official plugins are published independently of the site release
    for origin in ${lib.strings.escapeShellArgs (import ./plugins/origins.nix)}; do
      if curl --disable --fail --silent --show-error --location --max-time 30 \
        --output "$work/registry.json" "$origin/index.json"; then
        break
      fi
      rm -f "$work/registry.json"
    done
    jq -esS --arg version "$version" --arg hash "$hash" \
      --arg runtime "$(<"$work/runtime-version")" --slurpfile registry "$work/registry.json" \
      -f ${./plugins/update.jq} "$site" > "$work/catalog.json"
    mv -t "$dir" "$work/phoenix-sources.json" "$work/runtime-version"
    # Replace the catalog last so it needs no rollback
    mv "$work/catalog.json" "$catalog"
  '';
}
