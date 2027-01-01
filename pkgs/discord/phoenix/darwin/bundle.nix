{
  brotli,
  callPackage,
  expiryPatcher,
  daveKeychain ? callPackage ./dave-keychain.nix { },
  insert-dylib,
  lib,
  python314,
  rcodesign,
  patchHost,
  patcher,
  runtimeLibrary,
  withSunbird,
  stdenvNoCC,
  src,
  version,
  meta,
}:
let
  bun = callPackage ../../../../nix/bun/bun.nix { };
  python =
    if signPatchedApp then
      python314.withPackages (ps: [
        ps.macholib
        ps.pyyaml
      ])
    else
      python314;
  withRuntime = runtimeLibrary != null;
  signPatchedApp = patchHost || withRuntime;
  # Sunbird restarts via open(1); Equicord attaches only after malloc re-exec
  runtimeEnv =
    if withSunbird then
      ''SUNBIRD "$app"''
    else if withRuntime then
      "DISCORD_DESKTOP_MALLOC_REEXEC 1"
    else
      "";
in
stdenvNoCC.mkDerivation {
  pname = "discord-phoenix-unwrapped";
  inherit src version meta;
  passthru = lib.attrsets.optionalAttrs signPatchedApp { inherit daveKeychain; };
  strictDeps = true;
  nativeBuildInputs = [
    brotli
    python
  ]
  ++ lib.lists.optionals signPatchedApp [
    insert-dylib
    rcodesign
  ]
  ++ lib.lists.optionals patchHost [
    bun
    expiryPatcher
  ];
  dontUnpack = true;
  # Keep upstream signatures wherever the bundle is not modified
  dontFixup = true;
  installPhase = ''
    runHook preInstall
    app="$out/Applications/Discord Phoenix.app"
    mkdir -p "$app" "$out/bin"
    # Keep distro metadata out of the Applications directory shared by profiles
    brotli -dc "$src" | tar -xf - -C "$app" --strip-components=2 \
      --wildcards 'files/*.app/*'
    # Direct execs need the same executable and environment as Launch Services
    binaryName=$(${python.interpreter} ${./prepare-wrapper.py} \
      "$app/Contents/Info.plist" wrapper-args ${runtimeEnv})
    executable="$app/Contents/MacOS/$binaryName"
    test -x "$executable"
    ${lib.strings.optionalString patchHost ''
      bun ${../patch/patch.ts} ${patcher} "$executable" arm64-v8a
      phoenix-patch-expiry "$executable"
    ''}
    ${
      # A fixed dependency needs no DYLD environment entitlement. Keep the
      # signature metadata for signing.py to read before it re-signs the host
      lib.strings.optionalString withRuntime
        ''insert_dylib --inplace --no-strip-codesig ${runtimeLibrary} "$executable"''
    }
    ${lib.strings.optionalString signPatchedApp ''
      insert_dylib --inplace --no-strip-codesig \
        "${daveKeychain}/lib/libnixcord-dave-keychain.dylib" "$executable"
      ${python.interpreter} ${../patch/signing.py} rcodesign "$app" "$executable" ${lib.strings.optionalString withRuntime "--allow-jit"}
    ''}
    ln -s "$executable" "$out/bin/discord-phoenix"
    mkdir -p "$out/nix-support"
    mv wrapper-args "$out/nix-support/"
    runHook postInstall
  '';
}
