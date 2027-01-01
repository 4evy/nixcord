let
  pins = {
    version = "0.9.0-unstable-2027-01-01";

    source = {
      owner = "sunbird-tools";
      repo = "sunbird";
      rev = "7d8e234aef672aebeb762bd130f5050b68880f87";
      hash = "sha256-29nCqB7e2o3S0HoWBYwiWBxLuKbOHiRPKoChINERH+k=";
    };
    cargoHash = "sha256-qU9e0ybbAWETLdj14Rr+KUNaOZeQCSA7DexIMAqC2NU=";
  };
in
{
  lib,
  callPackage,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
  clang,
  sqlite,
  curl,
  glib,
  fontconfig,
  gst_all_1,
  libxcb,
  wayland,
  darwinMinVersionHook,
  version ? pins.version,
  source ? fetchFromGitHub pins.source,
  cargoHash ? pins.cargoHash,
  cargoDeps ? null,
  cargoArtifacts ? null,
  extraPatches ? [ ],
  phoenixSources ? lib.trivial.importJSON ./phoenix-sources.json,
  phoenixSource ? phoenixSources.${stdenv.hostPlatform.system} or null,
  runtimeVersion ? lib.strings.fileContents ./runtime-version,
  pluginCatalog ? callPackage ./plugins/catalog.nix { },
}:
let
  inherit (stdenv.hostPlatform) isDarwin isLinux;
  buildLoader = callPackage ../discord/phoenix/build-loader.nix { };
in
buildLoader (finalAttrs: {
  pname = "sunbird";
  inherit
    version
    cargoHash
    cargoDeps
    cargoArtifacts
    ;
  src = source;
  loaderCrate = "phoenix-loader";
  library = "libphoenix";

  patches = [
    ./external-launcher.patch
    ./darwin-pulley.patch
  ]
  ++ extraPatches;
  patchFlags = [
    "-p1"
    "--fuzz=0"
  ];

  nativeBuildInputs = lib.lists.optional isLinux clang;
  buildInputs = [ sqlite ] ++ lib.lists.optional isDarwin (darwinMinVersionHook "13.0");
  env.SUNBIRD_VERSION = runtimeVersion;

  postFixup = lib.strings.optionalString isLinux ''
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
  '';

  passthru = {
    # Share the source and vendored crates without shipping the plugin runtime
    expiryPatcher = rustPlatform.buildRustPackage {
      pname = "phoenix-patch-expiry";
      inherit (finalAttrs) version src cargoDeps;
      strictDeps = true;
      nativeBuildInputs = lib.lists.optional isLinux clang;
      env.RUSTFLAGS = "--remap-path-prefix=${finalAttrs.cargoDeps}=vendor";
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
    inherit phoenixSource pluginCatalog;
    inherit (finalAttrs.passthru.pluginCatalog) pluginInfo plugins;
    withPlugins = callPackage ./plugins/bundle.nix { sunbird = finalAttrs.finalPackage; };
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
      with-plugins =
        let
          registryPlugin = lib.lists.findFirst (
            name: finalAttrs.passthru.pluginInfo.${name} ? registry
          ) null (builtins.attrNames finalAttrs.passthru.pluginInfo);
          bomJs = (
            callPackage (
              { runCommandLocal }:
              runCommandLocal "bom-plugin.js" { } ''
                printf '\xef\xbb\xbfconst ok = true;\n' > "$out"
              ''
            ) { }
          );
          bundled = finalAttrs.finalPackage.withPlugins (
            p: lib.lists.optional (registryPlugin != null) p.${registryPlugin} ++ [ bomJs ]
          );
        in
        callPackage ./test-library.nix {
          package = bundled;
          runtimeVersion = finalAttrs.env.SUNBIRD_VERSION;
        };
      phoenix-desktop =
        (callPackage ../discord/phoenix { sunbird = finalAttrs.finalPackage; }).tests.desktop;
    };
  };

  meta = {
    description = "Plugin runtime for Discord Phoenix";
    homepage = "https://github.com/sunbird-tools/sunbird";
    changelog = "https://github.com/sunbird-tools/sunbird/commit/${
      finalAttrs.src.rev or finalAttrs.version
    }";
    license = lib.licenses.eupl12;
    maintainers = [ lib.maintainers._4evy ];
    platforms = builtins.attrNames phoenixSources;
  };
})
