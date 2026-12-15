{
  callPackage,
  lib,
  git,
}:
let
  buildClientMod = lib.customisation.extendMkDerivation {
    constructDrv = callPackage ../bun/build-package.nix { };
    excludeDrvArgNames = [
      "bunLock"
      "bunDepsHash"
      "buildWebExtension"
      "browserDir"
      "patcherPath"
    ];
    extendDrvArgs =
      finalAttrs:
      {
        pname,
        bunLock,
        bunDepsHash,
        patches ? [ ],
        env ? { },
        meta ? { },
        buildWebExtension ? false,
        browserDir ? "dist",
        patcherPath ? "patcher.js",
        ...
      }@args:
      let
        envPrefix = lib.strings.toUpper pname;
        displayName = lib.strings.toSentenceCase pname;
        postPatch = ''
          cp ${bunLock} bun.lock
          bun ${./prepare-package.ts}
          substituteInPlace package.json \
            --replace-fail 'node ' 'bun ' \
            --replace-fail 'pnpm ' 'bun run --bun '
          # Extension assembly and browser consumers copy bundles without sidecars
          # Keep dependency notices in the distributed JavaScript instead
          substituteInPlace scripts/build/common.mjs \
            --replace-fail 'legalComments: "linked"' 'legalComments: "eof"'
        '';
      in
      {
        inherit patches postPatch;
        env = {
          "${envPrefix}_REMOTE" = "${finalAttrs.src.owner}/${finalAttrs.src.repo}";
          "${envPrefix}_HASH" = finalAttrs.src.rev;
        }
        // env;
        bunDeps = (callPackage ../bun/fetch-deps.nix { }) {
          name = "${finalAttrs.pname}-bun-deps";
          inherit (finalAttrs) src;
          # Build-only customizations (e.g. user plugins) don't prepare the cache
          inherit patches postPatch;
          hash = bunDepsHash;
        };
        nativeBuildInputs = [ git ];
        buildFlags = [
          "--standalone"
          "--disable-updater"
        ];
        buildPhase = ''
          runHook preBuild
          flagsArray=()
          concatTo flagsArray buildFlags
          bun run --bun ${if buildWebExtension then "buildWeb" else "build"} "''${flagsArray[@]}"
          runHook postBuild
        '';
        installPhase = ''
          runHook preInstall
          cp --recursive ${if buildWebExtension then "${browserDir}/chromium-unpacked" else "dist"} "$out"
          cp package.json "$out/"
          runHook postInstall
        '';
        meta = {
          description =
            if buildWebExtension then "${displayName} web extension" else "${displayName} Discord client mod";
          license = lib.licenses.gpl3Only;
          platforms = lib.platforms.unix;
        }
        // meta;
        passthru = {
          inherit browserDir patcherPath;
          installsPackageJson = true;
          webExtension = buildClientMod (args // { buildWebExtension = true; });
          updateScript = callPackage ../bun/update-script.nix { } {
            inherit patches;
            attrPath = pname;
            extraArgs = [ "--version=branch=main" ];
            prepareLockfile = ''
              bun ${./prepare-package.ts}
            '';
            postUpdate = ''
              dependency=$(nix eval --raw ${lib.strings.escapeShellArg ".#${pname}.src.urls"} --apply builtins.head)
              source=$(nix build --no-link --print-out-paths ${lib.strings.escapeShellArg ".#${pname}.src"})
              bun ${./prepare-package.ts} "$source" package.json
              bun add --dev --lockfile-only --ignore-scripts "${pname}@$dependency"
              bun ${./normalize-lockfile.ts} ${lib.strings.escapeShellArg pname}
              bun install --lockfile-only --ignore-scripts --save-text-lockfile
            '';
          };
        };
      };
  };
in
buildClientMod
