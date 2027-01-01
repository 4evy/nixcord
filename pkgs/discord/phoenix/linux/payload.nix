{
  lib,
  stdenvNoCC,
  brotli,
  callPackage,
  expiryPatcher,
  patchHost,
  patcher,
  src,
  version,
  meta,
}:
let
  bun = callPackage ../../../../nix/bun/bun.nix { };
in
stdenvNoCC.mkDerivation {
  pname = "discord-phoenix-payload";
  inherit src version meta;
  strictDeps = true;
  dontUnpack = true;
  # FHS runs this tree directly, native Linux applies ELF fixups separately
  dontFixup = true;
  nativeBuildInputs = [
    brotli
  ]
  ++ lib.lists.optionals patchHost [
    bun
    expiryPatcher
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    brotli -dc "$src" | tar -x --strip-components=1 -C "$out" files
    # ARM64 distros can use the channel name (e.g. DiscordDevelopment)
    hostPath="$out/bin/discord-phoenix"
    if [[ ! -x "$hostPath" ]]; then
      hosts=("$out"/bin/Discord*)
      if [[ ''${#hosts[@]} != 1 || ! -f ''${hosts[0]} || ! -x ''${hosts[0]} ]]; then
        echo "Expected one executable Discord host in bin/" >&2
        exit 1
      fi
      hostPath=''${hosts[0]}
      ln -s "''${hostPath##*/}" "$out/bin/discord-phoenix"
    fi
    ${lib.strings.optionalString patchHost ''
      bun ${../patch/patch.ts} ${patcher} "$hostPath" ${
        if stdenvNoCC.hostPlatform.isx86_64 then "x86_64" else "arm64-v8a"
      }
      phoenix-patch-expiry "$hostPath"
    ''}
    runHook postInstall
  '';
}
