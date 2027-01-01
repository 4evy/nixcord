# Supply the pins once and keep the same override interface for both clients
base:
let
  buildClientMod =
    {
      callPackage,
      lib,
      fetchFromGitHub,
      source ? fetchFromGitHub base.source,
      version ? base.version,
      bunLock ? base.bunLock,
      bunDepsHash ? base.bunDepsHash,
      bunDeps ? null,
      nodeModules ? null,
      extraPatches ? [ ],
      buildFlags ? [
        "--standalone"
        "--disable-updater"
      ],
      userPlugins ? { },
      buildWebExtension ? false,
      buildBrowser ? false,
    }@args:
    let
      inherit (base) pname;
      browserDir = base.browserDir or "dist";
      patcherPath = base.patcherPath or "patcher.js";
      envPrefix = lib.strings.toUpper pname;
      displayName = lib.strings.toSentenceCase pname;
      web = buildBrowser || buildWebExtension;
      bunPkg = callPackage ../../nix/bun/bun.nix { };
      buildBunPackage = callPackage ../bun/build-package.nix { };
      variant = overrides: callPackage buildClientMod (args // overrides);
      prepareDeps = ''
        cp ${bunLock} bun.lock
        bun ${./prepare-package.ts}
      '';
      dependencyPatches = base.patches or [ ];
      pluginAttrs = import ./user-plugins.nix { inherit lib; } userPlugins {
        inherit buildFlags;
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
      };
    in
    assert lib.asserts.assertMsg (
      !(buildBrowser && buildWebExtension)
    ) "${pname}: choose either the browser bundle or the web extension";
    buildBunPackage (finalAttrs: {
      inherit pname version;
      src = source;
      patches = dependencyPatches ++ extraPatches;
      inherit (pluginAttrs) buildFlags postPatch;

      env = {
        "${envPrefix}_REMOTE" = "${finalAttrs.src.owner or base.source.owner}/${
          finalAttrs.src.repo or base.source.repo
        }";
        "${envPrefix}_HASH" = finalAttrs.src.rev or finalAttrs.version;
      };
      bunDeps = lib.trivial.defaultTo ((callPackage ../bun/fetch-deps.nix { }) {
        name = "${pname}-bun-deps";
        inherit (finalAttrs) src;
        patches = dependencyPatches;
        postPatch = prepareDeps;
        hash = bunDepsHash;
      }) bunDeps;
      configurePhase = ''
        runHook preConfigure
        cp --recursive --reflink=auto ${finalAttrs.passthru.nodeModules} node_modules
        chmod --recursive u+w node_modules
        runHook postConfigure
      '';
      preBuild = ''
        # Store mtimes are normalized to 1970, not the revision's date
        if [[ "$version" == *-unstable-????-??-?? ]]; then
          SOURCE_DATE_EPOCH=$(date --utc --date="''${version##*-unstable-}" +%s)
          export SOURCE_DATE_EPOCH
        fi
      '';
      buildPhase = ''
        runHook preBuild
        flagsArray=()
        concatTo flagsArray buildFlags
        bun run --bun ${
          if web then "buildWeb" else "build"
        } ${lib.strings.optionalString buildBrowser "--skip-extension"} "''${flagsArray[@]}"
        runHook postBuild
      '';
      installPhase = ''
        runHook preInstall
        ${
          if buildBrowser then
            ''
              mkdir --parents "$out"
              cp ${browserDir}/browser.{js,css} "$out/"
            ''
          else
            ''
              cp --recursive ${if buildWebExtension then "${browserDir}/chromium-unpacked" else "dist"} "$out"
            ''
        }
        runHook postInstall
      '';
      postInstall = ''
        cp package.json "$out/"
      '';
      meta = {
        description =
          if buildWebExtension then
            "${displayName} web extension"
          else if buildBrowser then
            "${displayName} browser bundle"
          else
            "${displayName} Discord client mod";
        license = lib.licenses.gpl3Plus;
        platforms = bunPkg.meta.platforms;
      }
      // base.meta;
      passthru = {
        # All three targets use the same offline install, including user builds
        nodeModules = lib.trivial.defaultTo (buildBunPackage {
          name = "${pname}-node-modules";
          inherit (finalAttrs) src bunDeps;
          patches = dependencyPatches;
          postPatch = prepareDeps;
          dontBuild = true;
          dontFixup = true;
          installPhase = ''
            runHook preInstall
            mv node_modules "$out"
            runHook postInstall
          '';
        }) nodeModules;

        inherit
          browserDir
          patcherPath
          userPlugins
          bunLock
          ;
        installsPackageJson = true;
        webExtension = variant {
          buildWebExtension = true;
          buildBrowser = false;
        };
        browser = variant {
          buildWebExtension = false;
          buildBrowser = true;
        };
        updateScript = callPackage ./update.nix {
          inherit pname;
          patches = dependencyPatches;
        };
      };
    });
in
buildClientMod
