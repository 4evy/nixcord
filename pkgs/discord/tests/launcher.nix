{ pkgs }:

let
  inherit (pkgs) lib;

  trueBin = lib.meta.getExe' pkgs.coreutils "true";
  specialCommandLineArg = "--flag=quote\"backslash\\space y";

  compileAndSmoke =
    {
      name,
      stageModules ? trueBin,
      appDataDir ? "",
      modDataDir ? "",
      modDataEnv ? "",
      modDataSuffix ? "/Library/Application Support/Vencord",
      expectedDataDir ? "$HOME/Library/Application Support/nixcord",
      expectedModDir ? "",
      commandLineArgs ? [ ],
      expectedArgs ? [ ],
      expectedStatus ? 0,
    }:
    let
      launcher = pkgs.callPackage ../platforms/darwin/launcher {
        configuration = {
          directories = [
            {
              name = "DISCORD_USER_DATA_DIR";
              configured = appDataDir;
              suffix = "Library/Application Support/nixcord";
            }
          ]
          ++ lib.lists.optional (modDataEnv != "") {
            name = modDataEnv;
            configured = modDataDir;
            suffix = lib.strings.removePrefix "/" modDataSuffix;
          };
          stage_modules = stageModules;
          modules_dir = "modules";
          target = "${name}-target";
          command_line_args = commandLineArgs;
        };
      };
    in
    ''
      cat > ${name}-target <<'EOF'
      #!${pkgs.runtimeShell}
      test -z "''${NIXCORD_RELAUNCH+x}" || exit 1
      printf '%s\n' "$@" > ${name}.args
      printf '%s\n' "$DISCORD_USER_DATA_DIR" > ${name}.data-dir
      printf '%s\n' "''${VENCORD_USER_DATA_DIR-}''${EQUICORD_USER_DATA_DIR-}" > ${name}.mod-dir
      EOF
      chmod +x ${name}-target

      cp ${lib.meta.getExe launcher} ${name}
      mkdir --parents bin
      ln --symbolic "$PWD/${name}" "bin/${name}"
      ${
        if expectedStatus == 0 then
          ''
            ./bin/${name} --launcher-smoke
            printf '%s\n' ${lib.strings.escapeShellArgs expectedArgs} > ${name}.expected
            diff --unified ${name}.expected ${name}.args
            ${lib.strings.optionalString (commandLineArgs != [ ]) ''
              NIXCORD_RELAUNCH=1 ./bin/${name} ${lib.strings.escapeShellArgs expectedArgs}
              diff --unified ${name}.expected ${name}.args
            ''}
            diff --unified <(printf '%s\n' "${expectedDataDir}") ${name}.data-dir
            diff --unified <(printf '%s\n' "${expectedModDir}") ${name}.mod-dir
          ''
        else
          ''
            set +o errexit
            ./bin/${name} --launcher-smoke
            status=$?
            set -o errexit
            test "$status" -eq ${toString expectedStatus}
            test ! -e ${name}.args
          ''
      }
    '';
in
pkgs.runCommand "discord-launcher-check" { } ''
  unset DISCORD_USER_DATA_DIR VENCORD_USER_DATA_DIR EQUICORD_USER_DATA_DIR NIXCORD_RELAUNCH

  cat > failing-stage-modules <<'EOF'
  #!${pkgs.runtimeShell}
  exit 23
  EOF
  chmod +x failing-stage-modules

  cat > check-environment <<'EOF'
  #!${pkgs.runtimeShell}
  set -o errexit -o nounset
  test -z "''${NIXCORD_RELAUNCH+x}"
  test "$DISCORD_USER_DATA_DIR" = "$HOME/Library/Application Support/nixcord"
  test "$VENCORD_USER_DATA_DIR" = "$HOME/Library/Application Support/Vencord"
  EOF
  chmod +x check-environment

  ${compileAndSmoke {
    name = "discord-launcher-full";
    stageModules = "./check-environment";
    modDataEnv = "VENCORD_USER_DATA_DIR";
    expectedModDir = "$HOME/Library/Application Support/Vencord";
    commandLineArgs = [
      "--enable-blink-features=MiddleClickAutoscroll"
      "--ozone-platform-hint=auto"
      "--enable-wayland-ime"
      specialCommandLineArg
      "--profilé=тест"
      ""
    ];
    expectedArgs = [
      "--enable-blink-features=MiddleClickAutoscroll"
      "--ozone-platform-hint=auto"
      "--enable-wayland-ime"
      specialCommandLineArg
      "--profilé=тест"
      ""
      "--launcher-smoke"
    ];
  }}
  # Configured flags must precede `--` so runtime positional arguments stay intact
  ./bin/discord-launcher-full -- discord://example
  printf '%s\n' \
    "--enable-blink-features=MiddleClickAutoscroll" \
    "--ozone-platform-hint=auto" \
    "--enable-wayland-ime" \
    ${lib.strings.escapeShellArg specialCommandLineArg} \
    "--profilé=тест" \
    "" \
    "--" \
    "discord://example" > discord-launcher-full.dash.expected
  diff --unified discord-launcher-full.dash.expected discord-launcher-full.args
  ${compileAndSmoke {
    name = "discord-launcher-minimal";
    expectedArgs = [ "--launcher-smoke" ];
  }}
  ${compileAndSmoke {
    name = "discord-launcher-helper-failure";
    stageModules = "./failing-stage-modules";
    expectedStatus = 23;
  }}

  ${compileAndSmoke {
    name = "discord-launcher-configured";
    appDataDir = "/tmp/client données";
    modDataDir = "/tmp/Equicord settings";
    modDataEnv = "EQUICORD_USER_DATA_DIR";
    expectedDataDir = "/tmp/client données";
    expectedModDir = "/tmp/Equicord settings";
    expectedArgs = [ "--launcher-smoke" ];
  }}

  DISCORD_USER_DATA_DIR="$TMPDIR/inherited data" ./discord-launcher-minimal
  grep --fixed-strings --line-regexp "$TMPDIR/inherited data" discord-launcher-minimal.data-dir
  DISCORD_USER_DATA_DIR="$TMPDIR/ignored" EQUICORD_USER_DATA_DIR="$TMPDIR/ignored" \
    ./discord-launcher-configured
  grep --fixed-strings --line-regexp '/tmp/client données' discord-launcher-configured.data-dir
  grep --fixed-strings --line-regexp '/tmp/Equicord settings' discord-launcher-configured.mod-dir
  rm discord-launcher-minimal.args
  if DISCORD_USER_DATA_DIR=relative ./discord-launcher-minimal; then
    echo 'relative data directory was accepted' >&2
    exit 1
  fi
  test ! -e discord-launcher-minimal.args

  touch "$out"
''
