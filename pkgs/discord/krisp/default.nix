{
  lib,
  stdenvNoCC,
  brotli,
  python314,
  runCommand,
  darwin ? null,
  krispSrc,
  patchKrispIndex,
}:
let
  krispPython = python314.withPackages (ps: [
    ps.lief
    ps.capstone
  ]);
in
runCommand "discord-krisp-module"
  {
    nativeBuildInputs = [
      brotli
      patchKrispIndex
    ];
  }
  ''
    mkdir --parents "$out"
    brotli --decompress < ${krispSrc} | tar --extract --file=- --strip-components=1 --directory "$out"
    ${krispPython.interpreter} ${./patch/binary.py} "$out/discord_krisp.node"
    patch-krisp-index "$out/index.js"
    ${lib.strings.optionalString stdenvNoCC.hostPlatform.isDarwin ''
      source ${darwin.signingUtils}
      sign "$out/discord_krisp.node"
    ''}
  ''
