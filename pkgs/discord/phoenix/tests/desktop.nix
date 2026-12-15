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
          python3 - '${package}/Applications/Discord Phoenix.app/Contents' '${package.version}' <<'PY'
          import os
          import plistlib
          import sys
          from pathlib import Path

          contents = Path(sys.argv[1])
          with (contents / 'Info.plist').open('rb') as f:
              info = plistlib.load(f)
          version = info['CFBundleShortVersionString']
          build = info['CFBundleVersion']
          assert sys.argv[2] in (version, f'{version}.{build}'), (version, build)
          executable = contents / 'MacOS' / info['CFBundleExecutable']
          assert executable.is_file() and os.access(executable, os.X_OK), executable
          PY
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
