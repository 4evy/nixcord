{
  callPackage,
  lib,
  fixDarwinDylibNames,
  rcodesign,
}:
(callPackage ../../../../nix/rust-package.nix { }) {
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
}
