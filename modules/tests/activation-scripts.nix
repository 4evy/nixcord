{ pkgs }:

let
  inherit (pkgs) lib;
  testRoot = "/tmp/activation-scripts-test";
  settings = {
    extraValue = true;
    quotedValue = "it's preserved";
    regressionValue = "override";
  };
  homeDirectory = "${testRoot}/home";
  dorionStorage =
    if pkgs.stdenvNoCC.hostPlatform.isDarwin then
      "${homeDirectory}/Library/WebKit/com.spikehd.dorion/WebsiteData/Default"
    else
      "${homeDirectory}/.local/share/dorion/profiles/default/webdata/localstorage";
  setupDorionVencordSettings = import ../lib/activation.nix {
    inherit lib pkgs homeDirectory;
    dorionVencordSettings = settings;
  };
  sqlite = lib.meta.getExe pkgs.sqlite;
in
pkgs.runCommand "activation-scripts-test" { } ''
  rm --recursive --force ${lib.strings.escapeShellArg testRoot}
  mkdir --parents ${lib.strings.escapeShellArg dorionStorage}
  dorion_db=${lib.strings.escapeShellArg "${dorionStorage}/settings.sqlite3"}
  unrelated_db=${lib.strings.escapeShellArg "${dorionStorage}/unrelated.sqlite3"}
  ${sqlite} "$dorion_db" \
    "CREATE TABLE ItemTable (key TEXT PRIMARY KEY, value BLOB); INSERT INTO ItemTable VALUES ('VencordSettings', X'00');"
  ${sqlite} "$unrelated_db" \
    "CREATE TABLE ItemTable (key TEXT PRIMARY KEY, value BLOB);"

  ${setupDorionVencordSettings}

  expected_hex=$(printf '%s' ${lib.strings.escapeShellArg (builtins.toJSON settings)} \
    | ${lib.meta.getExe' pkgs.iconv "iconv"} --from-code=UTF-8 --to-code=UTF-16LE \
    | ${lib.meta.getExe pkgs.xxd} -postscript | tr --delete '\n' | tr '[:lower:]' '[:upper:]')
  actual_hex=$(${sqlite} "$dorion_db" \
    "SELECT hex(value) FROM ItemTable WHERE key = 'VencordSettings';")
  test "$actual_hex" = "$expected_hex"
  test "$(${sqlite} "$unrelated_db" 'SELECT COUNT(*) FROM ItemTable;')" -eq 0

  rm --recursive --force ${lib.strings.escapeShellArg testRoot}
  touch "$out"
''
