{
  brotli,
  bun,
  callPackage,
  expiryPatcher,
  fixDarwinDylibNames,
  insert-dylib,
  lib,
  python3,
  rcodesign,
  patchStandalone,
  patcher,
  runtimeLibrary,
  withSunbird,
  stdenvNoCC,
  src,
  version,
  meta,
}:
let
  withRuntime = runtimeLibrary != null;
  signPatchedApp = patchStandalone || withRuntime;
  # Sunbird restarts via open(1); Equicord attaches only after malloc re-exec
  runtimeEnv =
    if withSunbird then
      ''SUNBIRD "$app"''
    else if withRuntime then
      "DISCORD_DESKTOP_MALLOC_REEXEC 1"
    else
      "";
  daveKeychain = (callPackage ../../../../nix/rust-package.nix { }) {
    pname = "phoenix-dave-keychain";
    crate = ../patch/dave-keychain.rs;
    nativeBuildInputs = [
      fixDarwinDylibNames
      rcodesign
    ];
    env = {
      CARGO_PROFILE_RELEASE_OPT_LEVEL = "s";
      CARGO_PROFILE_RELEASE_PANIC = "abort";
      RUSTFLAGS = "-Dwarnings";
    };
    # Match the host's macOS 13 minimum after stdenv sets its default
    preBuild = ''
      export MACOSX_DEPLOYMENT_TARGET=13.0
    '';
    postInstall = ''
      mv "$out/lib/libphoenix_dave_keychain.dylib" "$out/lib/libnixcord-dave-keychain.dylib"
    '';
    postFixup = ''
      rcodesign sign --config-file /dev/null "$out/lib/libnixcord-dave-keychain.dylib"
    '';
    meta.platforms = lib.platforms.darwin;
  };
in
stdenvNoCC.mkDerivation {
  pname = "discord-phoenix-unwrapped";
  inherit src version meta;
  passthru = lib.attrsets.optionalAttrs signPatchedApp { inherit daveKeychain; };
  strictDeps = true;
  nativeBuildInputs = [
    brotli
    (
      if signPatchedApp then
        python3.withPackages (ps: [
          ps.macholib
          ps.pyyaml
        ])
      else
        python3
    )
  ]
  ++ lib.lists.optionals signPatchedApp [
    insert-dylib
    rcodesign
  ]
  ++ lib.lists.optionals patchStandalone [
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
    binaryName=$(python3 - "$app/Contents/Info.plist" ${runtimeEnv} <<'PY'
    import plistlib
    import sys

    with open(sys.argv[1], "rb") as plist:
        info = plistlib.load(plist)
    print(info["CFBundleExecutable"])
    with open("wrapper-args", "wb") as args:
        for key, value in info.get("LSEnvironment", {}).items():
            args.write(b"--set-default\0" + key.encode() + b"\0" + value.encode() + b"\0")
        if len(sys.argv) > 2:
            key, value = sys.argv[2:]
            info.setdefault("LSEnvironment", {})[key] = value
            with open(sys.argv[1], "wb") as plist:
                plistlib.dump(info, plist, sort_keys=False)
            args.write(b"--set\0" + key.encode() + b"\0" + value.encode() + b"\0")
    PY
    )
    executable="$app/Contents/MacOS/$binaryName"
    test -x "$executable"
    ${lib.strings.optionalString patchStandalone ''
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
      python3 ${../patch/signing.py} rcodesign "$app" "$executable" ${lib.strings.optionalString withRuntime "--allow-jit"}
    ''}
    ln -s "$executable" "$out/bin/discord-phoenix"
    mkdir -p "$out/nix-support"
    mv wrapper-args "$out/nix-support/"
    runHook postInstall
  '';
}
