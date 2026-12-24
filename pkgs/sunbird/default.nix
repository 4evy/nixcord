{
  lib,
  callPackage,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
  clang,
  pkg-config,
  sqlite,
  curl,
  glib,
  fontconfig,
  gst_all_1,
  libxcb,
  wayland,
  darwinMinVersionHook,
  fixDarwinDylibNames,
  rcodesign,
}:
let
  inherit (stdenv.hostPlatform) isDarwin isLinux system;
  phoenixSources = lib.trivial.importJSON ./phoenix-sources.json;
  # Use Cargo's usual release parallelism and avoid reoptimizing every
  # dependency at link time when only the loader changed
  releaseEnv = cargoDeps: {
    CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
    CARGO_PROFILE_RELEASE_LTO = "off";
    # Don't retain the vendor tree through file paths in panic messages
    RUSTFLAGS = "--remap-path-prefix=${cargoDeps}=vendor";
  };
  loaderInputs = [ pkg-config ] ++ lib.lists.optional isLinux clang;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sunbird";
  version = "0.8.7-unstable-2026-12-23";

  src = fetchFromGitHub {
    owner = "sunbird-tools";
    repo = "sunbird";
    rev = "bce75ed94b862a1ddd5fa1db0b7343bd4e681302";
    hash = "sha256-UF5PshLMywKliXzrpnDYTYlSyjU/zAeiYf/S6jzWOww=";
  };
  # Keep the workspace manifests with the fixed-output vendor sources.
  # Neither the snapshot date nor edits to Rust files should invalidate them
  cargoDepsName = finalAttrs.pname;
  cargoHash = "sha256-xEbWfvxdkU8iCi/CfTPw5S0rLP0r1gA7gLHuUou+Owo=";
  depsExtraArgs.postBuild = ''
    mkdir "$out/workspace"
    cp --parents Cargo.toml Cargo.lock .cargo/config.toml crates/*/Cargo.toml "$out/workspace"
  '';

  # Cargo fingerprints source paths and mtimes. Use the store directly rather
  # than a fresh vendor copy under a different Darwin build directory each time
  cargoDepsHook = ''
    cargoVendorDir=vendor
    ln -s "$cargoDeps" "$sourceRoot/$cargoVendorDir"
  '';

  cargoArtifacts = rustPlatform.buildRustPackage {
    name = "sunbird-dependencies";
    inherit (finalAttrs)
      cargoDeps
      cargoDepsHook
      cargoBuildFlags
      buildInputs
      ;
    src = "${finalAttrs.cargoDeps.vendorStaging}/workspace";
    nativeBuildInputs = loaderInputs;
    env = releaseEnv finalAttrs.cargoDeps;
    # Resolve exactly the loader's feature graph without compiling Sunbird
    postPatch = ''
      for crate in crates/*; do
        mkdir "$crate/src"
        touch "$crate/src/lib.rs"
      done
    '';
    doCheck = false;
    installPhase = ''
      runHook preInstall
      cargo clean --offline --workspace --release --target ${stdenv.hostPlatform.rust.rustcTarget}
      mv target "$out"
      runHook postInstall
    '';
    dontFixup = true;
  };

  preBuild = ''
    cp -R --preserve=timestamps --reflink=auto "$cargoArtifacts" target
    chmod -R u+w target
  '';

  patches = [ ./external-launcher.patch ] ++ lib.lists.optional isDarwin ./darwin-pulley.patch;
  patchFlags = [
    "-p1"
    "--fuzz=0"
  ];

  nativeBuildInputs =
    loaderInputs
    ++ lib.lists.optionals isDarwin [
      fixDarwinDylibNames
      rcodesign
    ];
  buildInputs = [ sqlite ] ++ lib.lists.optional isDarwin (darwinMinVersionHook "13.0");
  env = releaseEnv finalAttrs.cargoDeps // {
    SUNBIRD_VERSION = lib.strings.fileContents ./runtime-version;
  };
  cargoBuildFlags = [
    "--locked"
    "-p"
    "phoenix-loader"
    "--lib"
  ];
  doCheck = false;

  installPhase = ''
    runHook preInstall
    install -Dm755 target/${stdenv.hostPlatform.rust.rustcTarget}/release/libphoenix${stdenv.hostPlatform.extensions.sharedLibrary} \
      -t "$out/lib"
    runHook postInstall
  '';

  postFixup =
    lib.strings.optionalString isLinux ''
      # Sunbird calls dlopen from libphoenix, so the host's RUNPATH is not enough
      patchelf --add-rpath "${
        lib.strings.makeLibraryPath [
          curl
          fontconfig
          glib
          gst_all_1.gstreamer
          libxcb
          wayland
        ]
      }" "$out/lib/libphoenix.so"
    ''
    + lib.strings.optionalString isDarwin ''
      # Re-sign after fixDarwinDylibNames updates the dylib's install name
      rcodesign sign --config-file /dev/null "$out/lib/libphoenix.dylib"
    '';

  passthru = {
    # Share the source and vendored crates without shipping the plugin runtime
    expiryPatcher = rustPlatform.buildRustPackage {
      pname = "phoenix-patch-expiry";
      inherit (finalAttrs) version src cargoDeps;
      nativeBuildInputs = lib.lists.optional isLinux clang;
      postPatch = ''
        install -Dm644 ${./patch-expiry.rs} crates/sigs/src/bin/phoenix-patch-expiry.rs
      '';
      cargoBuildFlags = [
        "-p"
        "phoenix-sigs"
        "--bin"
        "phoenix-patch-expiry"
      ];
      buildFeatures = [ "file" ];
      doCheck = false;
    };
    phoenixSource = phoenixSources.${system};
    pluginCatalog = callPackage ./plugins/catalog.nix { };
    inherit (finalAttrs.passthru.pluginCatalog) pluginInfo plugins;
    withPlugins =
      selection:
      let
        selected =
          if lib.trivial.isFunction selection then selection finalAttrs.passthru.plugins else selection;
      in
      if selected == { } then
        finalAttrs.finalPackage
      else
        callPackage ./plugins/bundle.nix {
          sunbird = finalAttrs.finalPackage;
          plugins = selected;
        };
    updateScript = lib.meta.getExe (
      callPackage ./update.nix {
        updateSource = nix-update-script {
          attrPath = "sunbird";
          extraArgs = [
            "--flake"
            "--version=branch=main"
            "--use-github-releases"
            "--version-regex=^v?([0-9]+[.][0-9]+[.][0-9]+-unstable-[0-9-]+)$"
            "--override-filename=pkgs/sunbird/default.nix"
          ];
        };
      }
    );
    tests = {
      plugin-catalog = finalAttrs.passthru.pluginCatalog;
      library = callPackage ./test-library.nix {
        package = finalAttrs.finalPackage;
        runtimeVersion = finalAttrs.env.SUNBIRD_VERSION;
      };
      phoenix-desktop =
        (callPackage ../discord/phoenix { sunbird = finalAttrs.finalPackage; }).tests.desktop;
    };
  };

  meta = {
    description = "Plugin runtime for Discord Phoenix";
    homepage = "https://github.com/sunbird-tools/sunbird";
    changelog = "https://github.com/sunbird-tools/sunbird/commit/${finalAttrs.src.rev}";
    license = lib.licenses.eupl12;
    maintainers = [ lib.maintainers._4evy ];
    platforms = builtins.attrNames phoenixSources;
  };
})
