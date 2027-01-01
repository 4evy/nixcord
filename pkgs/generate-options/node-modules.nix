{ callPackage, lib }:
(callPackage ../bun/fetch-deps.nix { }) {
  name = "plugin-generator-bun-deps";
  src = lib.fileset.toSource {
    root = ../..;
    fileset = (import ./filesets.nix { inherit lib; }).manifests;
  };
  hash = "sha256-4XiN0xZmeYciBPhFt1/leLv9jq9Uj5gXsS4kAn8fXiM=";
}
