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
  discord-module-staging = check ./staging.nix;
  discord-update-sources = check ./sources.nix;
}
//
  lib.attrsets.optionalAttrs
    (lib.meta.availableOn stdenv.hostPlatform (callPackage ../metadata.nix { }))
    {
      discord-package-arguments = check ./arguments.nix;
    }
