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
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sunbird";
  version = "0.8.4-unstable-2026-12-16";

  src = fetchFromGitHub {
    owner = "sunbird-tools";
    repo = "sunbird";
    rev = "9ef395db9013f1e8565475afce77cb6be432b32f";
    hash = "sha256-bu6kPiICxL+2RprwAu2Ge4rlSKVqGBjdlJHCRuNbDTM=";
  };
  cargoHash = "sha256-071pNkk2e+vPVlTN3mX2uQ1e/sgsdw6VPWjTCQzV4x0=";

  patches = [
    ./external-launcher.patch
    ./expiry-locator.patch
  ]
  ++ lib.lists.optional isDarwin ./darwin-pulley.patch;
  patchFlags = [
    "-p1"
    "--fuzz=0"
  ];

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.lists.optional isLinux clang
  ++ lib.lists.optionals isDarwin [
    fixDarwinDylibNames
    rcodesign
  ];
  buildInputs = [ sqlite ] ++ lib.lists.optional isDarwin (darwinMinVersionHook "13.0");
  env.SUNBIRD_VERSION = lib.strings.fileContents ./runtime-version;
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
      inherit (finalAttrs)
        version
        src
        cargoDeps
        patchFlags
        ;
      patches = [ ./expiry-locator.patch ];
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
