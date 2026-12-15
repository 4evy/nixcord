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
  discord-install = check ./install.nix;
  discord-launcher = check ./launcher.nix;
  discord-package-arguments = check ./arguments.nix;
}
// lib.attrsets.optionalAttrs stdenv.hostPlatform.isLinux {
  discord-linux-scripts = check ./staging.nix;
  discord-update-sources = check ./sources.nix;
}
