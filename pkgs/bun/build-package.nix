{
  lib,
  stdenvNoCC,
  stdenv,
  callPackage,
  nodejs,
  writableTmpDirAsHomeHook,
  autoPatchelfHook,
  zlib,
}:
let
  bun = callPackage ../../nix/bun/bun.nix { };
  inherit (stdenvNoCC.hostPlatform) isLinux isMusl;
  incompatibleLibc = if isMusl then "gnu" else "musl";
in
lib.customisation.extendMkDerivation {
  constructDrv = stdenvNoCC.mkDerivation;
  extendDrvArgs = finalAttrs: args: {
    strictDeps = args.strictDeps or true;
    nativeBuildInputs =
      (args.nativeBuildInputs or [ ])
      ++ [
        bun
        nodejs
        writableTmpDirAsHomeHook
      ]
      ++ lib.lists.optional isLinux autoPatchelfHook;
    buildInputs =
      (args.buildInputs or [ ])
      ++ lib.lists.optionals isLinux [
        stdenv.cc.cc.lib
        zlib
      ];
    configurePhase =
      args.configurePhase or ''
        runHook preConfigure
        export BUN_INSTALL_CACHE_DIR="$TMPDIR/bun-cache"
        cp --recursive "${finalAttrs.bunDeps}" "$BUN_INSTALL_CACHE_DIR"
        chmod --recursive u+w "$BUN_INSTALL_CACHE_DIR"
        bun install --offline --frozen-lockfile --ignore-scripts --linker hoisted
        ${lib.strings.optionalString isLinux ''
          # Bun installs both libc variants; discard binaries for the other libc
          find node_modules -type f -name '*-${incompatibleLibc}.node' -delete
          find node_modules -depth -type d -name '*-${incompatibleLibc}' -exec rm --recursive --force {} \;
          autoPatchelf node_modules
        ''}
        patchShebangs --build node_modules
        runHook postConfigure
      '';
  };
}
