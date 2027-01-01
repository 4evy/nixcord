{
  inputs,
  pkgs,
  packages,
}:
let
  inherit (pkgs) lib;
  # Host modules follow inputs.nixpkgs; the independently pinned client package
  # set may target a different release, which nix-darwin rejects as a host
  hostPkgs =
    if inputs.nixpkgs.outPath == inputs.nixpkgs-packages.outPath then
      pkgs
    else
      import inputs.nixpkgs {
        inherit (pkgs.stdenv.hostPlatform) system;
        config.allowUnfree = true;
      };
  discordIntegrationChecks = lib.attrsets.optionalAttrs (packages ? discord) (
    lib.attrsets.mapAttrs
      (_: args: packages.discord.override ({ inherit (packages) vencord equicord; } // args))
      {
        discord-with-vencord.withVencord = true;
        discord-with-vencord-openasar = {
          withVencord = true;
          withOpenASAR = true;
        };
        discord-with-equicord.withEquicord = true;
        discord-with-krisp.withKrisp = true;
      }
    // {
      discord-multiple-branches-with-equicord-krisp = pkgs.buildEnv {
        name = "discord-multiple-branches-with-equicord-krisp";
        paths =
          map
            (
              package:
              package.override {
                withEquicord = true;
                withKrisp = true;
                inherit (packages) equicord;
              }
            )
            [
              packages.discord
              packages.discord-ptb
              packages.discord-canary
            ];
      };
    }
  );
  packageTests =
    prefix: name:
    lib.attrsets.mapAttrs' (test: lib.attrsets.nameValuePair "${prefix}-${test}") (
      packages.${name}.tests or { }
    );
  nonFlake = import ../.. { inherit pkgs; };
  nonFlakeInterface =
    let
      nonFlakeNixos = import (lib.path.append pkgs.path "nixos/lib/eval-config.nix") {
        system = "x86_64-linux";
        modules = [ nonFlake.nixosModules.nixcord ];
      };
    in
    assert nonFlake.packages.vencord.drvPath == packages.vencord.drvPath;
    assert nonFlake.packages.goofcord.drvPath == packages.goofcord.drvPath;
    assert nonFlake ? homeModules;
    assert nonFlake ? nixosModules;
    assert nonFlake ? darwinModules;
    assert !nonFlakeNixos.config.programs.nixcord.enable;
    pkgs.runCommandLocal "non-flake-interface" { } "touch $out";
in
import ../../modules/tests { inherit pkgs; }
// discordIntegrationChecks
// packageTests "discord-phoenix-patched" "discord-phoenix-patched"
// packageTests "discord-sunbird" "sunbird"
// packageTests "discord-equicord-phoenix" "equicord-phoenix"
// lib.attrsets.optionalAttrs (packages ? moonlight) {
  discord-moonlight-catalog-sync = packages.moonlight.tests.catalog-sync;
}
// lib.attrsets.optionalAttrs (packages ? discord-phoenix) {
  discord-phoenix-desktop = packages.discord-phoenix.tests.desktop;
}
// {
  non-flake-interface = nonFlakeInterface;
  hm-writable-files = import ../../modules/tests/hm-writable-files.nix {
    pkgs = hostPkgs;
    inherit (inputs) home-manager;
  };
  module-integration = import ../../modules/tests/module-integration.nix {
    pkgs = hostPkgs;
    inherit (inputs) home-manager nix-darwin;
  };
  flake-interface = import ../../modules/tests/flake-interface.nix {
    pkgs = hostPkgs;
    inherit inputs;
    inherit (inputs) self;
  };
}
