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
  packagesFor = pkgs: import ./pkgs { inherit pkgs revision; };
  packages = packagesFor pkgs;
  moduleOutputs = import ./nix/mk-module-outputs.nix {
    file = "${toString ./.}/default.nix";
    getClientPackages = args: packagesFor args.pkgs;
  };
  overlay = final: _previous: {
    nixcord = packagesFor final;
  };
in
packages
// moduleOutputs
// {
  inherit packages overlay;
  overlays.default = overlay;
}
