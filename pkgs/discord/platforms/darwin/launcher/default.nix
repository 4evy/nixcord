{ callPackage, configuration }:
(callPackage ../../../../../nix/rust-package.nix { }) {
  pname = "discord-launcher";
  crate = ./.;
  env.NIXCORD_LAUNCHER_CONFIG = builtins.toJSON configuration;
}
