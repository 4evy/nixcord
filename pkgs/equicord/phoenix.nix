{
  lib,
  stdenv,
  stdenvNoCC,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpm_10,
  pnpmConfigHook,
  nodejs,
  rustPlatform,
  pkg-config,
  aws-lc,
  curl,
  sqlite,
  gst_all_1,
  darwinMinVersionHook,
  fixDarwinDylibNames,
  rcodesign,
  nix-update-script,
}:
let
  inherit (stdenv.hostPlatform) isDarwin isLinux;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "equicord-phoenix";
  version = "devbuild-unstable-2026-12-17";

  src = fetchFromGitHub {
    owner = "Equicord";
    repo = "Equicord-2";
    rev = "da66399dfdd6b77b1893fb5c56263cb03041c43f";
    hash = "sha256-1K0t1BTBzae7mCSrpObh3q2LQpUzgzAZajLT8s55OYE=";
  };
  cargoHash = "sha256-zCL13+Jd0EbNmTR5nzTfJU9ZLPJ1LfXImQudpVnHqFA=";
  passthru.pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname src;
    sourceRoot = "source/plugins";
    pnpm = pnpm_10;
    fetcherVersion = 5;
    hash = "sha256-CRG4K5kx1UmojFJPyfqad+VKLOD4S75P/K4v4zrmPp8=";
  };

  # Capture the definitions evaluated by the bundler, including dynamic settings
  # and choices. Generating options should not require compiling the Rust loader
  passthru.pluginBundles = stdenvNoCC.mkDerivation {
    pname = "equicord-phoenix-plugins";
    inherit (finalAttrs) src version;
    inherit (finalAttrs.passthru) pnpmDeps;
    pnpmRoot = "plugins";
    nativeBuildInputs = [
      nodejs
      pnpm_10
      pnpmConfigHook
    ];
    postPatch = ''
      substituteInPlace plugins/bundle.ts \
        --replace-fail 'const bundles = await' 'const catalog = [];
      const bundles = await' \
        --replace-fail 'const plugin = metadata(dir, code);' 'const plugin = metadata(dir, code);
          const { name, description, required, enabledByDefault, settings } = plugin;
          // Keep the shape but not volatile data such as TextReplace rule IDs
          const definitions = Object.fromEntries(Object.entries(settings?.def ?? {}).map(([key, def]) => {
              // Phoenix supplies soundpack IDs at runtime, outside the build sandbox
              if (name === "CustomSounds" && key === "soundpack" && Object.getOwnPropertyDescriptor(def, "options")?.get) {
                  return [key, { type: "string", description: def.description, default: "" }];
              }
              if (def.type === "custom" && def.default && typeof def.default === "object") {
                  return [key, { ...def, type: Array.isArray(def.default) ? "list" : "object", default: undefined }];
              }
              return [key, def];
          }));
          catalog.push({ name, description, required, enabledByDefault, settings: definitions });' \
        --replace-fail 'await bundleQuickCss(root);' 'await bundleQuickCss(root);
      catalog.sort((a, b) => a.name < b.name ? -1 : a.name > b.name ? 1 : 0);
      await writeFile(join(out, "../catalog.json"), JSON.stringify(catalog,
          (_, value) => typeof value === "bigint" ? String(value) : value));'
    '';
    buildPhase = ''
      runHook preBuild
      pnpm --dir plugins run bundle
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      mv dist "$out"
      runHook postInstall
    '';
  };

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.lists.optionals isDarwin [
    fixDarwinDylibNames
    rcodesign
  ];
  buildInputs = [
    aws-lc
    sqlite
  ]
  ++ lib.lists.optionals isDarwin [
    curl
    (darwinMinVersionHook "13.0")
  ];

  postPatch = ''
    # The source archive has no .git and Nix owns updates to the library
    substituteInPlace crates/equicord-loader/build.rs \
      --replace-fail '.unwrap_or_default();' '.unwrap_or_else(|| "${finalAttrs.src.rev}".to_owned());'
    substituteInPlace crates/equicord-loader/src/lib.rs \
      --replace-fail 'components::settings::tabs::updater::start();' ""
  '';
  # The loader embeds both the JS plugins and the Quick CSS editor at compile time
  preBuild = ''
    ln -s ${finalAttrs.passthru.pluginBundles} dist
  '';
  cargoBuildFlags = [
    "--locked"
    "-p"
    "equicord-loader"
    "--lib"
  ];
  doCheck = false;

  installPhase = ''
    runHook preInstall
    install -Dm755 target/${stdenv.hostPlatform.rust.rustcTarget}/release/libequicord${stdenv.hostPlatform.extensions.sharedLibrary} \
      -t "$out/lib"
    runHook postInstall
  '';
  postFixup =
    lib.strings.optionalString isLinux ''
      # SQLite is linked by soname and the audio player dlopens GStreamer
      patchelf --add-rpath "${
        lib.strings.makeLibraryPath [
          sqlite
          gst_all_1.gstreamer
        ]
      }" "$out/lib/libequicord.so"
    ''
    + lib.strings.optionalString isDarwin ''
      rcodesign sign --config-file /dev/null "$out/lib/libequicord.dylib"
    '';

  passthru.updateScript = nix-update-script {
    attrPath = "equicord-phoenix";
    extraArgs = [
      "--flake"
      "--version=branch=main"
    ];
  };
  meta = {
    description = "Equicord plugin runtime for Discord Phoenix";
    homepage = "https://github.com/Equicord/Equicord-2";
    license = lib.licenses.gpl3Plus;
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
    maintainers = [ lib.maintainers._4evy ];
  };
})
