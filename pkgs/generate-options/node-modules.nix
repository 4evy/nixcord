{ callPackage, lib }:
(callPackage ../bun/fetch-deps.nix { }) {
  name = "plugin-generator-bun-deps";
  src = lib.fileset.toSource {
    root = ../..;
    fileset = (import ./filesets.nix { inherit lib; }).manifests;
  };
  hash = "sha256-iCiKA6NraaLKM7D0/IJ1KvxegxoHCsS9JOdHlvX7sjo=";
}
