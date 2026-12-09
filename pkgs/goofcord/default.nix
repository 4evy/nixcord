{
  lib,
  goofcord,
  stdenv,
  fetchFromGitHub,
  autoPatchelfHook,
  libx11,
  libxtst,
  callPackage,
  makeBinaryWrapper,
  makeShellWrapper,
  copyDesktopItems,
  rcodesign,
}:
goofcord.overrideAttrs (
  finalAttrs: old:
  let
    bunDepsHash = "sha256-Ti4r85p1NPZRC4gPJRXDZwcHloBOberISBGe4bMiJiE=";
    dependencyPatches = [ ./dependencies.patch ];
  in
  {
    version = "2.3.2";
    src = fetchFromGitHub {
      owner = "Milkshiift";
      repo = "GoofCord";
      tag = "v${finalAttrs.version}";
      hash = "sha256-LvMzcThKx3VXB6dG4VuB6OolO/kFm98pq0M6ENk79Zs=";
    };

    node-modules = (callPackage ../bun/build-package.nix { }) (modules: {
      pname = "${finalAttrs.pname}-modules";
      inherit (finalAttrs) version src;
      patches = dependencyPatches;
      postPatch = "cp ${./bun.lock} bun.lock";
      bunDeps = (callPackage ../bun/fetch-deps.nix { }) {
        name = "${finalAttrs.pname}-bun-deps";
        inherit (modules) src patches postPatch;
        hash = bunDepsHash;
      };
      buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
        libx11
        libxtst
      ];
      dontBuild = true;
      installPhase = ''
        runHook preInstall
        cp --recursive node_modules "$out"
        runHook postInstall
      '';
    });
    patches = (old.patches or [ ]) ++ dependencyPatches;
    env =
      builtins.removeAttrs (old.env or { }) [
        "GOOFCORD_PATCHCORD_PATH"
        "GOOFCORD_VENBIND_PATH"
      ]
      // lib.attrsets.optionalAttrs stdenv.hostPlatform.isDarwin {
        CSC_IDENTITY_AUTO_DISCOVERY = "false";
      };
    nativeBuildInputs =
      lib.lists.subtractLists (lib.lists.optionals stdenv.hostPlatform.isDarwin [
        copyDesktopItems
        makeShellWrapper
      ]) (old.nativeBuildInputs or [ ])
      ++ lib.lists.optional stdenv.hostPlatform.isLinux autoPatchelfHook
      ++ lib.lists.optionals stdenv.hostPlatform.isDarwin [
        makeBinaryWrapper
        rcodesign
      ];
    configurePhase = ''
      runHook preConfigure
      cp --recursive ${finalAttrs.node-modules} node_modules
      chmod --recursive u+w node_modules
      patchShebangs --build node_modules
      runHook postConfigure
    '';
    buildPhase =
      builtins.replaceStrings
        [
          "bun run build -- --skipTypecheck"
          "node node_modules/electron-builder/out/cli/cli.js"
          "-c.npmRebuild=false"
          "cp -r "
        ]
        [
          "bun run --bun build --skipTypecheck"
          "bun --bun node_modules/electron-builder/cli.js"
          "--config.nativeModules.npmRebuild=false"
          # electron-builder 27 rejects Nix's external library symlinks on Linux
          "cp -r${lib.optionalString stdenv.hostPlatform.isLinux "L"} "
        ]
        old.buildPhase;
    meta = (old.meta or { }) // {
      platforms = lib.platforms.linux ++ [ "aarch64-darwin" ];
    };

    passthru = (old.passthru or { }) // {
      updateScript = callPackage ../bun/update-script.nix { } {
        patches = dependencyPatches;
        attrPath = "goofcord";
      };
      bunDeps = finalAttrs.node-modules.bunDeps;
    };
  }
  // lib.attrsets.optionalAttrs stdenv.hostPlatform.isDarwin {
    desktopItems = [ ];

    installPhase = ''
      runHook preInstall

      mkdir --parents "$out/Applications" "$out/bin"
      mv dist/mac*/GoofCord.app "$out/Applications/GoofCord.app"
      makeWrapper \
        "$out/Applications/GoofCord.app/Contents/MacOS/GoofCord" \
        "$out/bin/goofcord"

      runHook postInstall
    '';

    # Seal the complete Electron app after fixup so nested frameworks and
    # resources form one valid ad-hoc-signed bundle
    postFixup = (old.postFixup or "") + ''
      ${lib.meta.getExe rcodesign} sign \
        --code-signature-flags runtime \
        --entitlements-xml-file ${finalAttrs.src}/build/entitlements.mac.plist \
        ${
          lib.trivial.pipe
            [ "" " (Renderer)" " (GPU)" " (Plugin)" ]
            [
              (lib.concatMap (
                suffix:
                let
                  helper = "Contents/Frameworks/GoofCord Helper${suffix}.app";
                in
                [
                  "--code-signature-flags"
                  "${helper}:runtime"
                  "--entitlements-xml-file"
                  "${helper}:${finalAttrs.src}/build/entitlements.mac.plist"
                ]
              ))
              lib.escapeShellArgs
            ]
        } \
        "$out/Applications/GoofCord.app"
    '';
  }
)
