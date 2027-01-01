let
  pins = {
    version = "devbuild-unstable-2026-12-22";

    source = {
      owner = "Equicord";
      repo = "Equicord-2";
      rev = "49b9d616d3b7629313bcf70dcaa2d998e3be6c2c";
      hash = "sha256-YWJ0TtMpKSGw8BryP2c1lRsk8N/dUeqdHPYmROm6cfM=";
    };
    cargoHash = "sha256-zbKi4FWTgTFY3pkmNqO2cRh06YSTjgRfuxQOOFTI8kw=";
    pnpmDepsHash = "sha256-T9dQFxh7DY+HAunMvTDiGGBcj4ki89ThGoTkQQWfzuY=";
  };
in
{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpm_10,
  callPackage,
  runCommand,
  python3,
  aws-lc,
  curl,
  sqlite,
  gst_all_1,
  darwinMinVersionHook,
  nix-update-script,
  version ? pins.version,
  source ? fetchFromGitHub pins.source,
  cargoHash ? pins.cargoHash,
  cargoDeps ? null,
  cargoArtifacts ? null,
  extraPatches ? [ ],
  pnpmDepsHash ? pins.pnpmDepsHash,
  pnpmDeps ? null,
  pluginBundles ? null,
}:
let
  inherit (stdenv.hostPlatform) isDarwin isLinux;
  buildLoader = callPackage ../discord/phoenix/build-loader.nix { };
in
buildLoader (finalAttrs: {
  pname = "equicord-phoenix";
  inherit
    version
    cargoHash
    cargoDeps
    cargoArtifacts
    ;
  src = source;
  loaderCrate = "equicord-loader";
  library = "libequicord";
  patches = extraPatches;
  passthru.pnpmDeps = lib.trivial.defaultTo (fetchPnpmDeps {
    inherit (finalAttrs) pname src;
    sourceRoot = "source/plugins";
    pnpm = pnpm_10;
    fetcherVersion = 5;
    hash = pnpmDepsHash;
  }) pnpmDeps;

  passthru.pluginBundles = lib.trivial.defaultTo (callPackage ./phoenix-plugins.nix {
    inherit (finalAttrs) src version;
    inherit (finalAttrs.passthru) pnpmDeps;
    inherit pnpm_10;
  }) pluginBundles;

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
      --replace-fail '.unwrap_or_default();' '.unwrap_or_else(|| "${
        finalAttrs.src.rev or finalAttrs.version
      }".to_owned());'
    substituteInPlace crates/equicord-loader/src/lib.rs \
      --replace-fail 'components::settings::tabs::updater::start();' ""
  '';
  # The loader embeds both the JS plugins and the Quick CSS editor at compile time
  preBuild = ''
    ln -sfn ${finalAttrs.passthru.pluginBundles} dist
  '';
  postFixup = lib.strings.optionalString isLinux ''
    # SQLite is linked by soname and the audio player dlopens GStreamer
    patchelf --add-rpath "${
      lib.strings.makeLibraryPath [
        sqlite
        gst_all_1.gstreamer
      ]
    }" "$out/lib/libequicord.so"
  '';

  passthru.updateScript = nix-update-script {
    attrPath = "equicord-phoenix";
    extraArgs = [
      "--flake"
      "--version=branch=main"
      "--custom-dep=pnpmDeps"
      "--override-filename=pkgs/equicord/phoenix.nix"
    ];
  };
  passthru.tests.library = runCommand "equicord-phoenix-test-library" { } ''
    library=${finalAttrs.finalPackage}/${finalAttrs.passthru.libraryPath}
    ${python3.interpreter} ${../discord/phoenix/tests/load-library.py} "$library"
    touch "$out"
  '';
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
