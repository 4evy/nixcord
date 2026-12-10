{
  brotli,
  bun,
  expiryPatcher,
  insert-dylib,
  lib,
  makeBinaryWrapper,
  python3,
  rcodesign,
  patcher,
  sunbird,
}:
finalAttrs: {
  strictDeps = true;
  nativeBuildInputs = [
    brotli
    (if sunbird == null then bun else insert-dylib)
    makeBinaryWrapper
    (python3.withPackages (ps: [
      ps.macholib
      ps.pyyaml
    ]))
    rcodesign
  ]
  ++ lib.optional (sunbird == null) expiryPatcher;
  dontUnpack = true;
  # Keep upstream signatures on code that signing.py does not patch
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
    ${
      if sunbird == null then
        ''
          bun ${./patch/patch.ts} ${patcher} "$executable" arm64-v8a
          phoenix-patch-expiry "$executable"
        ''
      else
        # A fixed dependency needs no DYLD environment entitlement. Keep the
        # signature metadata for signing.py to read before it re-signs the host
        ''insert_dylib --inplace --no-strip-codesig ${sunbird}/lib/libphoenix.dylib "$executable"''
    }
    python3 ${./patch/signing.py} rcodesign "$app" "$executable"
    mapfile -d "" -t args < wrapper-args
    makeBinaryWrapper "$executable" "$out/bin/${finalAttrs.pname}" "''${args[@]}"
    runHook postInstall
  '';
}
