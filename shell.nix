{
  system ? builtins.currentSystem,
  sources ? import ./npins,
  nixpkgs ? sources.nixpkgs,
  pkgs ? import nixpkgs { inherit system; },
}:
import ./nix/shells/dev.nix { inherit pkgs; }
