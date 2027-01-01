{
  runCommand,
  python3,
  package,
  runtimeVersion,
}:
runCommand "sunbird-test-library" { } ''
  library=${package}/${package.libraryPath}
  # The catalog reads this stamp from the built loader to match plugin versions
  grep -aFq 'phoenix-version:${runtimeVersion};' "$library"

  # Resolve native dependencies eagerly without starting Phoenix or signing in
  ${python3.interpreter} ${../discord/phoenix/tests/load-library.py} "$library"
  touch "$out"
''
