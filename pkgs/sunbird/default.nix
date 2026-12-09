{
  lib,
  callPackage,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  clang,
  pkg-config,
  sqlite,
  curl,
  darwinMinVersionHook,
  fixDarwinDylibNames,
}:
let
  phoenixSources = lib.importJSON ./phoenix-sources.json;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sunbird";
  version = "0.8.0";

  src = fetchFromGitHub {
    owner = "sunbird-tools";
    repo = "sunbird";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uwEqevZqjC6C8YffqMdcX00kKOMiQdtg6ab7EOgHNlI=";
  };
  cargoHash = "sha256-0sSiM5Rum6Yu1GOCCnbbPHajGF8jM193/UwEvoInusk=";

  patches = [ ./external-launcher.patch ];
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
    patchelf --add-rpath "${lib.makeLibraryPath [ curl ]}" "$out/lib/libphoenix.so"
  '';

  passthru = {
    phoenixSource = phoenixSources.${stdenv.hostPlatform.system};
    updateScript = lib.getExe (callPackage ./update.nix { });
    tests = {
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
    changelog = "https://github.com/sunbird-tools/sunbird/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.eupl12;
    maintainers = [ lib.maintainers._4evy ];
    platforms = builtins.attrNames phoenixSources;
  };
})
