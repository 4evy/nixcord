{
  lib,
  stdenvNoCC,
  brotli,
  python314,
  runCommand,
  rcodesign,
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
    ]
    ++ lib.lists.optional stdenvNoCC.hostPlatform.isDarwin rcodesign;
  }
  ''
    mkdir --parents "$out"
    brotli --decompress < ${krispSrc} | tar --extract --file=- --strip-components=1 --directory "$out"
    ${krispPython.interpreter} ${./patch/binary.py} "$out/discord_krisp.node"
    patch-krisp-index "$out/index.js"
    ${lib.strings.optionalString stdenvNoCC.hostPlatform.isDarwin ''
      rcodesign sign --config-file /dev/null "$out/discord_krisp.node"
    ''}
  ''
