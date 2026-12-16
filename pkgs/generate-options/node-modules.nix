{ callPackage, lib }:
(callPackage ../bun/fetch-deps.nix { }) {
  name = "plugin-generator-bun-deps";
  src = lib.fileset.toSource {
    root = ../..;
    fileset = (import ./filesets.nix { inherit lib; }).manifests;
  };
  hash = "sha256-gTRXfQZPPEP1nUs1SQDJgXjpE9CZgGOLzoPqoYZ4A7o=";
}
