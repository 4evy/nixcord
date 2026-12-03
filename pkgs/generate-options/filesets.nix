{ lib }:
let
  root = ../..;
  inherit (lib.fileset) unions;
  workspaces = (lib.importJSON ../../package.json).workspaces;
  manifests = unions (
    [
      ../../bunfig.toml
      ../../package.json
      ../../bun.lock
    ]
    ++ map (workspace: lib.path.append root "${workspace}/package.json") workspaces
  );
  generatedPackageDirectories = [
    "build"
    "coverage"
    "dist"
    "node_modules"
  ];
  packageSources = lib.fileset.fromSource (
    lib.sources.cleanSourceWith {
      src = ../../packages;
      filter =
        path: type:
        let
          name = baseNameOf path;
        in
        lib.sources.cleanSourceFilter path type
        && !(type == "directory" && builtins.elem name generatedPackageDirectories)
        && !(lib.strings.hasSuffix ".tsbuildinfo" name);
    }
  );
in
{
  inherit manifests;
  project = unions [
    manifests
    ../../tsconfig.json
    ../../tsconfig.base.json
    ../../tsconfig.patching.json
    ../../modules/lib/tsconfig.json
    ../../modules/lib/legcord-build.ts
    ../../vitest.config.ts
    ../../docs/site/plugin-metadata
    ../../vite.config.shared.ts
    ../../modules/plugins/overrides.json
    ../../modules/plugins/deprecated.json
    ../../modules/plugins/migrations.nix
    packageSources
  ];
}
