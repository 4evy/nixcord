{ pkgs }:

{
  regression-matrix = import ./examples/regression-matrix.nix { inherit pkgs; };
  config-output = import ./modules/config-output { inherit pkgs; };
  disabled-module-output = import ./disabled-module-output.nix { inherit pkgs; };
  assertions = import ./modules/assertions { inherit pkgs; };
  activation-scripts = import ./activation-scripts.nix { inherit pkgs; };
  platform-paths = import ./platform-paths.nix { inherit pkgs; };
  darwin-activation-stage = import ./darwin-activation-stage.nix { inherit pkgs; };
  goofcord-support = import ./goofcord-support.nix { inherit pkgs; };
  user-plugins = import ./user-plugins.nix { inherit pkgs; };
}
// pkgs.lib.attrsets.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
  nixos-activation-safety = import ./nixos-activation-safety.nix { inherit pkgs; };
}
// import ../../pkgs/discord/tests.nix pkgs
