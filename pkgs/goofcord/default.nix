{
  lib,
  goofcord,
  electron,
  stdenv,
  fetchFromGitHub,
  autoPatchelfHook,
  libx11,
  libxtst,
  pipewire,
  pulseaudio,
  callPackage,
  makeBinaryWrapper,
  makeShellWrapper,
  copyDesktopItems,
  rcodesign,
}:
let
  goofcordWithBun = goofcord.override {
    inherit electron;
    bun = callPackage ../../nix/bun/bun.nix { };
  };
in
goofcordWithBun.overrideAttrs (
  finalAttrs: old:
  let
    inherit (stdenv.hostPlatform) isDarwin isLinux;
    entitlements = "${finalAttrs.src}/build/entitlements.mac.plist";
    # The generators use typescriptOld, not the type checker or lint tools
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
        hash = "sha256-UISgM5LHiwxUkIzP3CFptVgc75gtgT5kRM+g0YBKVSc=";
      };
      buildInputs = lib.lists.optionals isLinux [
        libx11
        libxtst
      ];
      dontBuild = true;
      installPhase = ''
        runHook preInstall
        mv node_modules "$out"
        runHook postInstall
      '';
    });
    # Do not inherit nixpkgs patches targeting a different GoofCord version
    patches =
      dependencyPatches
      # Bun 1.5 rejects Sass-style suffixes in plain CSS nesting
      ++ [ ./scrollbar-css.patch ]
      # System Electron's resourcesPath isn't the directory containing app.asar
      ++ lib.lists.optional isLinux ./linux-helpers.patch;
    env =
      builtins.removeAttrs (old.env or { }) [
        "GOOFCORD_PATCHCORD_PATH"
        "GOOFCORD_VENBIND_PATH"
      ]
      // lib.attrsets.optionalAttrs isDarwin {
        CSC_IDENTITY_AUTO_DISCOVERY = "false";
      };
    nativeBuildInputs =
      lib.lists.subtractLists (lib.lists.optionals isDarwin [
        copyDesktopItems
        makeShellWrapper
      ]) (old.nativeBuildInputs or [ ])
      ++ lib.lists.optional isLinux autoPatchelfHook
      ++ lib.lists.optionals isDarwin [
        makeBinaryWrapper
        rcodesign
      ];
    configurePhase = ''
      runHook preConfigure
      cp --recursive ${finalAttrs.node-modules} node_modules
      chmod --recursive u+w node_modules
      runHook postConfigure
    '';
    # electron-builder 27 rejects Nix's external library symlinks on Linux
    buildPhase = ''
      runHook preBuild

      cp -r${lib.strings.optionalString isLinux "L"} ${electron.dist} electron-dist
      chmod -R u+w electron-dist

      # GoofCord's beforePack hook already compiles the app and renderer assets
      bun --bun node_modules/electron-builder/cli.js \
        --dir \
        -c.electronDist=electron-dist \
        -c.electronVersion="${electron.version}" \
        --config.nativeModules.npmRebuild=false

      runHook postBuild
    '';
    # Make the compiled renderer scripts available without rebuilding Electron
    # for each Nixcord configuration
    postInstall =
      (old.postInstall or "")
      + ''
        mkdir -p "$out/libexec/goofcord"
        cp assets/{pre,post}Vencord.js "$out/libexec/goofcord/"
      ''
      + lib.strings.optionalString isLinux ''
        # Patchcord runs pactl, pw-dump, pw-link and pw-mon for audio sharing
        wrapProgramShell "$out/share/lib/goofcord/resources/patchcord" \
          --prefix PATH : "${
            lib.strings.makeBinPath [
              pipewire
              pulseaudio
            ]
          }"
      '';
    meta = (old.meta or { }) // {
      platforms = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
    };

    passthru = (old.passthru or { }) // {
      rendererAssets = "${finalAttrs.finalPackage}/libexec/goofcord";
      updateScript = callPackage ../bun/update-script.nix { } {
        patches = dependencyPatches;
        attrPath = "goofcord";
      };
      bunDeps = finalAttrs.node-modules.bunDeps;
    };
  }
  // lib.attrsets.optionalAttrs isDarwin {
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
        --entitlements-xml-file ${entitlements} \
        ${
          lib.trivial.pipe
            [ "" " (Renderer)" " (GPU)" " (Plugin)" ]
            [
              (lib.lists.concatMap (
                suffix:
                let
                  helper = "Contents/Frameworks/GoofCord Helper${suffix}.app";
                in
                [
                  "--code-signature-flags"
                  "${helper}:runtime"
                  "--entitlements-xml-file"
                  "${helper}:${entitlements}"
                ]
              ))
              lib.strings.escapeShellArgs
            ]
        } \
        "$out/Applications/GoofCord.app"
    '';
  }
)
