{
  lib,
  stdenvNoCC,
  brotli,
  bun,
  expiryPatcher,
  patchStandalone,
  patcher,
  src,
  version,
  meta,
}:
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
  ++ lib.lists.optionals patchStandalone [
    bun
    expiryPatcher
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    brotli -dc "$src" | tar -x --strip-components=1 -C "$out" files
    # Newer ARM64 distros name the host DiscordDevelopment
    hostPath="$out/bin/discord-phoenix"
    if [[ ! -x "$hostPath" ]]; then
      hostPath="$out/bin/DiscordDevelopment"
      if [[ ! -x "$hostPath" ]]; then
        echo "Phoenix payload has no executable host in bin/" >&2
        exit 1
      fi
      ln -s DiscordDevelopment "$out/bin/discord-phoenix"
    fi
    ${lib.strings.optionalString patchStandalone ''
      bun ${../patch/patch.ts} ${patcher} "$hostPath" ${
        if stdenvNoCC.hostPlatform.isx86_64 then "x86_64" else "arm64-v8a"
      }
      phoenix-patch-expiry "$hostPath"
    ''}
    runHook postInstall
  '';
}
