{
  lib,
  curl,
  jq,
  nix,
  writeShellApplication,
  updateSource,
}:
writeShellApplication {
  name = "update-sunbird";
  runtimeInputs = [
    curl
    jq
    nix
  ];
  text = ''
    ${lib.escapeShellArgs updateSource}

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
    stamp=$(curl -fsSL "https://api.github.com/repos/sunbird-tools/sunbird/commits/$rev" |
      jq -er '(.commit.committer.date | fromdateiso8601 | strftime("%Y.%m.%d.%H%M")) + "-" + .sha[:9]')
    printf '%s\n' "$stamp" > pkgs/sunbird/runtime-version
  '';
}
