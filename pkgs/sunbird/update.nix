{
  lib,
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
    curl
    gnutar
    gzip
    jq
    nix
  ];
  text = ''
    ${lib.escapeShellArgs updateSource}

    github() {
      local -a headers=()
      if [[ -n "''${GITHUB_TOKEN:-}" ]]; then
        headers=(-H "Authorization: Bearer $GITHUB_TOKEN")
      fi
      curl --fail --silent --show-error --max-time 30 "''${headers[@]}" \
        "https://api.github.com/repos/sunbird-tools/sunbird/$1"
    }

    # Keep the optional host paired with the build this Sunbird revision tested
    src=$(nix build --no-link --print-out-paths .#sunbird.src)
    jq -eS '
      .distros as $d | {
        "aarch64-darwin": $d["macos-aarch64"],
        "aarch64-linux": $d["linux-aarch64"],
        "x86_64-linux": $d["linux-x86_64"]
      } | map_values(
        if (.version and .url and (.sha256 | test("^[0-9a-f]{64}$"))) then
          {version, url, hash: ("sha256:" + .sha256)}
        else error("missing Sunbird desktop pin") end)
    ' "$src/web/discord.json" > pkgs/sunbird/phoenix-sources.json.new
    mv pkgs/sunbird/phoenix-sources.json{.new,}

    # Sunbird compares runtime versions by commit time, not the release tag
    rev=$(nix eval --raw .#sunbird.src.rev)
    stamp=$(github "commits/$rev" |
      jq -er '(.commit.committer.date | fromdateiso8601 | strftime("%Y.%m.%d.%H%M")) + "-" + .sha[:9]')
    printf '%s\n' "$stamp" > pkgs/sunbird/runtime-version

    # Pin a tagged archive, not the rolling assets.sunbird.tools catalog
    release=$(github releases/latest)
    version=$(jq -er '.tag_name | capture("^v(?<version>[0-9]+\\.[0-9]+\\.[0-9]+)$").version' <<<"$release")
    catalog=pkgs/sunbird/plugin-catalog.json
    digest=$(jq -er '.assets[] | select(.name == "site.tar.gz") | .digest' <<<"$release")
    hash=$(nix hash convert --hash-algo sha256 --to sri "$digest")
    if [[ "$version" != "$(jq -er .version "$catalog")" || "$hash" != "$(jq -er .hash "$catalog")" ]]; then
      archive=$(nix store prefetch-file --json --expected-hash "$hash" \
        "https://github.com/sunbird-tools/sunbird/releases/download/v$version/site.tar.gz")
      tar -xOf "$(jq -er .storePath <<<"$archive")" plugins/index.json |
        jq -eS --arg version "$version" --arg hash "$hash" '
          {version: $version, hash: $hash, plugins: (
            map(
              select(.name | test("^[A-Za-z0-9_-]+$"))
              | select(.format == null or .format == "js" or .format == "wasm")
              | ([(.platform // [])] | flatten | map(select(
                  test("^(desktop|linux(-(x86(_64)?|arm(64)?|aarch64))?|macos(-(arm(64)?|aarch64))?)$")
                ))) as $platforms
              | select(.platform == null or ($platforms | length > 0))
              | {key: .name, value: {
                  format: (.format // "js"),
                  description: (.description // ""),
                  platforms: $platforms
                }}
            ) | from_entries
          )}
          | select(.plugins != {})
        ' > "$catalog.new"
      mv "$catalog.new" "$catalog"
    fi
  '';
}
