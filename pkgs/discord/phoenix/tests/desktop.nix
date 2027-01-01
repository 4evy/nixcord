{
  lib,
  stdenvNoCC,
  runCommand,
  desktop-file-utils,
  python3,
  package,
}:
let
  inherit (stdenvNoCC.hostPlatform) isDarwin;
in
runCommand "${package.name}-test-desktop"
  {
    nativeBuildInputs = if isDarwin then [ python3 ] else [ desktop-file-utils ];
  }
  (
    ''
      test -x ${lib.meta.getExe package}
    ''
    + (
      if isDarwin then
        ''
          python3 ${./desktop.py} \
            '${package}/Applications/Discord Phoenix.app/Contents' '${package.version}'
        ''
      else
        ''
          entry=${package}/share/applications/com.discord.libdiscord.desktop
          desktop-file-validate "$entry"
          grep -Fx 'Exec=${package.meta.mainProgram} %u' "$entry"
          grep -E '^MimeType=(.*;)?x-scheme-handler/discord(;|$)' "$entry"
        ''
    )
    + ''
      touch "$out"
    ''
  )
