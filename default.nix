{
  system ? builtins.currentSystem,
  sources ? import ./npins,
  nixpkgs ? sources.nixpkgs,
  pkgs ? import nixpkgs {
    inherit system;
    config.allowUnfree = true;
  },
  revision ? "main",
}:
let
  inherit (import ./nix/package-outputs.nix { inherit revision; }) packagesFor overlay;
  packages = packagesFor pkgs;
  moduleOutputs = import ./nix/mk-module-outputs.nix {
    file = "${toString ./.}/default.nix";
    getClientPackages = args: packagesFor args.pkgs;
  };
in
packages
// moduleOutputs
// {
  inherit packages overlay;
  overlays.default = overlay;
}
