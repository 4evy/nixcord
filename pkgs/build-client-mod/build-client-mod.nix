{
  callPackage,
  lib,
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
        prepareDeps = ''
          cp ${bunLock} bun.lock
          bun ${./prepare-package.ts}
        '';
      in
      {
        inherit patches;
        postPatch = prepareDeps + ''
          # Extension assembly and browser consumers copy bundles without sidecars
          # Keep dependency notices in the distributed JavaScript instead
          substituteInPlace scripts/build/common.mjs \
            --replace-fail 'legalComments: "linked"' 'legalComments: "eof"'
          ${lib.strings.optionalString (pname == "vencord") ''
            # Unlike Equicord, Vencord passes seconds to JavaScript's Date APIs
            substituteInPlace scripts/build/common.mjs \
              --replace-fail 'Number(process.env.SOURCE_DATE_EPOCH) ||' \
                'Number(process.env.SOURCE_DATE_EPOCH) * 1000 ||'
          ''}
        '';
        env = {
          "${envPrefix}_REMOTE" = "${finalAttrs.src.owner}/${finalAttrs.src.repo}";
          "${envPrefix}_HASH" = finalAttrs.src.rev;
        }
        // env;
        bunDeps = (callPackage ../bun/fetch-deps.nix { }) {
          name = "${finalAttrs.pname}-bun-deps";
          inherit (finalAttrs) src;
          inherit patches;
          postPatch = prepareDeps;
          hash = bunDepsHash;
        };
        preBuild = ''
          # Store mtimes are normalized to 1970, not the revision's date
          SOURCE_DATE_EPOCH=$(date --utc --date="''${version##*-unstable-}" +%s)
          export SOURCE_DATE_EPOCH
        '';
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
          license = lib.licenses.gpl3Plus;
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
