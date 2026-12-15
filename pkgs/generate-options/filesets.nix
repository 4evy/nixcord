{ lib }:
let
  manifests = lib.fileset.unions (
    [
      ../../bunfig.toml
      ../../package.json
      ../../bun.lock
    ]
    ++ map (
      workspace: lib.path.append ../.. "${workspace}/package.json"
    ) (lib.trivial.importJSON ../../package.json).workspaces
  );
  packageSources = lib.trivial.pipe ../../packages [
    lib.sources.cleanSource
    (
      src:
      lib.sources.cleanSourceWith {
        inherit src;
        filter =
          path: type:
          let
            name = baseNameOf path;
          in
          !(
            type == "directory"
            && builtins.elem name [
              "build"
              "coverage"
              "dist"
              "node_modules"
            ]
          )
          && !(lib.strings.hasSuffix ".tsbuildinfo" name);
      }
    )
    lib.fileset.fromSource
  ];
in
{
  inherit manifests;
  project = lib.fileset.unions [
    manifests
    ../../tsconfig.json
    ../../tsconfig.base.json
    ../../tsconfig.patching.json
    ../../modules/lib/tsconfig.json
    ../../modules/lib/legcord/build.ts
    ../../vitest.config.ts
    ../../vite.config.shared.ts
    ../../modules/plugins/overrides.json
    ../../modules/plugins/deprecated.json
    ../../modules/plugins/migrations.nix
    packageSources
  ];
}
