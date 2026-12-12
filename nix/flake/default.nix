{ inputs }:
let
  inherit (inputs.nixpkgs-packages) lib;
  revision = lib.findFirst (rev: rev != null) "main" [
    (inputs.self.rev or null)
    (inputs.self.dirtyRev or null)
  ];
  inherit (import ../exports/packages.nix { inherit revision; }) packagesFor overlay;
  forSystem =
    system:
    let
      pkgs = import inputs.nixpkgs-packages {
        inherit system;
        config.allowUnfree = true;
      };
      packages = packagesFor pkgs;
      treefmt = inputs.treefmt-nix.lib.evalModule pkgs ../../treefmt.nix;
    in
    {
      inherit packages;
      apps = import ./apps.nix { inherit pkgs packages; };
      checks = (import ./checks.nix { inherit inputs pkgs packages; }).checks // {
        treefmt = treefmt.config.build.check inputs.self;
      };
      devShells = {
        default = import ../shells/dev.nix { inherit pkgs; };
        rust = import ../shells/rust.nix { inherit pkgs; };
        ci = import ../shells/ci.nix {
          pkgs = import inputs.nixpkgs-ci { inherit system; };
        };
      };
      formatter = treefmt.config.build.wrapper;
    };
  perSystem = lib.genAttrs [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ] forSystem;
in
import ./modules.nix { inherit inputs; }
// lib.genAttrs [ "packages" "apps" "checks" "devShells" "formatter" ] (
  output: lib.mapAttrs (_: outputs: outputs.${output}) perSystem
)
// {
  overlays.default = overlay;
}
