{ inputs }:
import ../mk-module-outputs.nix {
  file = "${inputs.self.outPath}/flake.nix";
  getClientPackages =
    { config, pkgs }:
    let
      # An explicitly selected system takes precedence over the consumer's pkgs
      system = config._module.args.system or pkgs.stdenv.hostPlatform.system;
    in
    inputs.self.packages.${system}
      or (throw "No flake packages are defined for system ${system}; use programs.nixcord.useGlobalPkgs or provide package outputs for that system");
}
