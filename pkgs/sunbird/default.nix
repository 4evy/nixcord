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
}:
let
  phoenixSources = lib.importJSON ./phoenix-sources.json;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sunbird";
  version = "0.8.2-unstable-2026-12-13";

  src = fetchFromGitHub {
    owner = "sunbird-tools";
    repo = "sunbird";
    rev = "678f6e97cae13cd73bc33e9b99158c96abe1877c";
    hash = "sha256-y1cQsaBh4hcjuHsxJwxMjw86n0mQNyfbGKjA6llRzuc=";
  };
  cargoHash = "sha256-4BZo8CmoCGd3SqPQ+yWzv943DCntvHkWluWsFIX2U0g=";

  patches = [
    ./external-launcher.patch
    ./expiry-locator.patch
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin ./darwin-pulley.patch;
  patchFlags = [
    "-p1"
    "--fuzz=0"
  ];
  postPatch = ''
    # The vendored sunhook-sys crate expects C sources from its git workspace
    ln -s ${finalAttrs.cargoDeps.vendorStaging}/git/*/shadowhook "$cargoDepsCopy/shadowhook"
  '';

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux clang
  ++ lib.optional stdenv.hostPlatform.isDarwin fixDarwinDylibNames;
  buildInputs = [ sqlite ] ++ lib.optional stdenv.hostPlatform.isDarwin (darwinMinVersionHook "13.0");
  env.SUNBIRD_VERSION = lib.fileContents ./runtime-version;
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

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    # Sunbird calls dlopen from libphoenix, so the host's RUNPATH is not enough
    patchelf --add-rpath "${
      lib.makeLibraryPath [
        curl
        fontconfig
        glib
        gst_all_1.gstreamer
        libxcb
        wayland
      ]
    }" "$out/lib/libphoenix.so"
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
      nativeBuildInputs = lib.optional stdenv.hostPlatform.isLinux clang;
      postPatch = finalAttrs.postPatch + ''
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
    phoenixSource = phoenixSources.${stdenv.hostPlatform.system};
    updateScript = lib.getExe (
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
      plugin-catalog = callPackage ./plugins/catalog.nix { };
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
