{ callPackage, lib }:
(callPackage ../bun/fetch-deps.nix { }) {
  name = "plugin-generator-bun-deps";
  src = lib.fileset.toSource {
    root = ../..;
    fileset = (import ./filesets.nix { inherit lib; }).manifests;
  };
  hash = "sha256-aXuKU6LwFGoTj72GeBvBU0x9QVtK8dDSDMAODt/h2ak=";
}
