{ callPackage, lib }:
(callPackage ../bun/fetch-deps.nix { }) {
  name = "plugin-generator-bun-deps";
  src = lib.fileset.toSource {
    root = ../..;
    fileset = (import ./filesets.nix { inherit lib; }).manifests;
  };
  hash = "sha256-mlDHa4gGNJYNZE7dJ4lCB3/3C+uYvtB33Pbrc9ulYBU=";
}
