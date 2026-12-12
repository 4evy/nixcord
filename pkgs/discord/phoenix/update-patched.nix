{
  coreutils,
  gitMinimal,
  jq,
  nix,
  writeShellApplication,
}:
writeShellApplication {
  name = "update-discord-phoenix-patched";
  runtimeInputs = [
    coreutils
    gitMinimal
    jq
    nix
  ];
  text = ''
    dir=pkgs/discord/phoenix
    pin=$dir/patcher.json
    repo=$(jq -er '"\(.owner)/\(.repo)"' "$pin")
    head=$(git ls-remote --exit-code "https://github.com/$repo.git" HEAD)
    rev=''${head%%$'\t'*}
    if [[ "$rev" != "$(jq -er .rev "$pin")" ]]; then
      archive=$(nix store prefetch-file --unpack --json \
        "https://github.com/$repo/archive/$rev.tar.gz")
      hash=$(jq -er .hash <<<"$archive")
      jq --arg rev "$rev" --arg hash "$hash" '. + {$rev, $hash}' "$pin" > "$pin.new"
      mv "$pin"{.new,}
    fi

    # Propose the already published hosts; CI promotes them only after patching
    cp "$dir/sources.json" "$dir/patched-sources.json"
  '';
}
