{
  runCommand,
  stdenv,
  python3,
  package,
  runtimeVersion,
}:
runCommand "sunbird-test-library" { } ''
  library=${package}/lib/libphoenix${stdenv.hostPlatform.extensions.sharedLibrary}
  # The catalog reads this stamp from the built loader to match plugin versions
  grep -aFq 'phoenix-version:${runtimeVersion};' "$library"

  # Resolve native dependencies eagerly without starting Phoenix or signing in
  ${python3.interpreter} - "$library" <<'PY'
  import ctypes
  import os
  import sys

  ctypes.CDLL(sys.argv[1], mode=os.RTLD_NOW)
  PY
  touch "$out"
''
