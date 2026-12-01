{ callPackage, lib }:
(callPackage ../bun/fetch-deps.nix { }) {
  name = "plugin-generator-bun-deps";
  src = import ../../nix/workspace-source.nix { inherit lib; };
  hash = "sha256-vYsHIF4XUxWYM5e7k8ecBXZr7fwFv2T4XKLlR/TK+tU=";
}
