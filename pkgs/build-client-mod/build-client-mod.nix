{
  callPackage,
  lib,
  git,
}:
lib.extendMkDerivation {
  constructDrv = callPackage ../bun/build-package.nix { };
  excludeDrvArgNames = [
    "bunLock"
    "bunDepsHash"
    "buildWebExtension"
    "browserDir"
  ];
  extendDrvArgs =
    finalAttrs:
    {
      pname,
      bunLock,
      bunDepsHash,
      patches ? [ ],
      buildWebExtension ? false,
      browserDir ? "dist",
      ...
    }:
    let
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
      passthru.installsPackageJson = true;
      passthru.updateScript = callPackage ../bun/update-script.nix { } {
        inherit patches;
        attrPath = pname;
        extraArgs = [ "--version=branch=main" ];
        prepareLockfile = ''
          bun ${./prepare-package.ts}
        '';
      };
    };
}
