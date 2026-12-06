{
  lib,
  stdenv,
  callPackage,
  ...
}:
let
  check = path: callPackage path { };
in
{
  discord-install = check ../../modules/tests/discord-install.nix;
  discord-launcher = check ../../modules/tests/discord-launcher.nix;
  discord-package-arguments = check ../../modules/tests/discord-package-arguments.nix;
}
// lib.optionalAttrs stdenv.hostPlatform.isLinux {
  discord-linux-scripts = check ../../modules/tests/discord-linux-scripts.nix;
  discord-update-sources = check ../../modules/tests/discord-update-sources.nix;
}
