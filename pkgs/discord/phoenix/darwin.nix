{
  brotli,
  bun,
  expiryPatcher,
  insert-dylib,
  lib,
  makeBinaryWrapper,
  python3,
  rcodesign,
  runCommandCC,
  rustc,
  patchStandalone,
  patcher,
  sunbird,
  commandLineArgs,
}:
finalAttrs:
let
  withSunbird = sunbird != null;
  signPatchedApp = patchStandalone || withSunbird;
  daveKeychain =
    runCommandCC "phoenix-dave-keychain"
      {
        nativeBuildInputs = [
          rcodesign
          rustc
        ];
      }
      ''
        mkdir -p "$out/lib"
        dylib="$out/lib/libnixcord-dave-keychain.dylib"
        # Match the host's macOS 13 minimum after stdenv sets its default
        MACOSX_DEPLOYMENT_TARGET=13.0 rustc --edition 2024 --crate-type cdylib -D warnings \
          -C opt-level=s -C panic=abort -C linker="$CC" \
          ${./patch/dave-keychain.rs} -o "$dylib"
        rcodesign sign --config-file /dev/null "$dylib"
      '';
in
{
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
    makeBinaryWrapper
  ]
  ++ lib.optionals signPatchedApp [
    insert-dylib
    rcodesign
  ]
  ++ lib.optionals patchStandalone [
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
    binaryName=$(python3 - "$app/Contents/Info.plist" <<'PY'
    import plistlib
    import sys

    with open(sys.argv[1], "rb") as plist:
        info = plistlib.load(plist)
    print(info["CFBundleExecutable"])
    with open("wrapper-args", "wb") as args:
        for key, value in info.get("LSEnvironment", {}).items():
            args.write(b"--set-default\0" + key.encode() + b"\0" + value.encode() + b"\0")
    PY
    )
    executable="$app/Contents/MacOS/$binaryName"
    test -x "$executable"
    ${lib.optionalString patchStandalone ''
      bun ${./patch/patch.ts} ${patcher} "$executable" arm64-v8a
      phoenix-patch-expiry "$executable"
    ''}
    ${lib.optionalString withSunbird (
      # A fixed dependency needs no DYLD environment entitlement. Keep the
      # signature metadata for signing.py to read before it re-signs the host
      ''insert_dylib --inplace --no-strip-codesig ${sunbird}/lib/libphoenix.dylib "$executable"''
    )}
    ${lib.optionalString signPatchedApp ''
      insert_dylib --inplace --no-strip-codesig \
        "${daveKeychain}/lib/libnixcord-dave-keychain.dylib" "$executable"
      python3 ${./patch/signing.py} rcodesign "$app" "$executable" ${lib.optionalString withSunbird "--sunbird"}
    ''}
    mapfile -d "" -t args < wrapper-args
    makeBinaryWrapper "$executable" "$out/bin/${finalAttrs.pname}" "''${args[@]}" \
      ${lib.escapeShellArgs (
        lib.concatMap (arg: [
          "--add-flag"
          arg
        ]) commandLineArgs
      )}
    runHook postInstall
  '';
}
