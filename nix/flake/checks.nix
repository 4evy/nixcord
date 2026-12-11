{
  inputs,
  pkgs,
  packages,
}:
let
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
  discordVariants = {
    discord-with-vencord = {
      withVencord = true;
    };
    discord-with-vencord-openasar = {
      withVencord = true;
      withOpenASAR = true;
    };
    discord-with-equicord = {
      withEquicord = true;
    };
    discord-with-krisp = {
      withKrisp = true;
    };
  };
  discordIntegrationChecks = pkgs.lib.optionalAttrs (packages ? discord) (
    pkgs.lib.mapAttrs (
      _: args: packages.discord.override ({ inherit (packages) vencord equicord; } // args)
    ) discordVariants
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
    name:
    pkgs.lib.mapAttrs' (test: pkgs.lib.nameValuePair "${name}-${test}") (packages.${name}.tests or { });
  nonFlake = import ../.. { inherit pkgs; };
  nonFlakeNixos = import (pkgs.lib.path.append pkgs.path "nixos/lib/eval-config.nix") {
    system = "x86_64-linux";
    modules = [ nonFlake.nixosModules.nixcord ];
  };
  nonFlakeInterface =
    assert nonFlake.packages.vencord.drvPath == packages.vencord.drvPath;
    assert nonFlake.packages.goofcord.drvPath == packages.goofcord.drvPath;
    assert nonFlake ? homeModules;
    assert nonFlake ? nixosModules;
    assert nonFlake ? darwinModules;
    assert !nonFlakeNixos.config.programs.nixcord.enable;
    pkgs.runCommandLocal "non-flake-interface" { } "touch $out";
in
{
  checks =
    import ../../modules/tests { inherit pkgs; }
    // discordIntegrationChecks
    // packageTests "discord-phoenix-patched"
    // packageTests "sunbird"
    // pkgs.lib.optionalAttrs (packages ? discord-phoenix) {
      discord-phoenix-desktop = packages.discord-phoenix.tests.desktop;
    }
    // pkgs.lib.optionalAttrs (pkgs.stdenv.hostPlatform.isLinux && packages ? discord-phoenix-patched) {
      discord-phoenix-fhs-launch =
        (packages.discord-phoenix-patched.override { useFHSEnv = true; }).tests.launch;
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
    };
}
