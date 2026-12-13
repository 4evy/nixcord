{
  lib,
  nixcord-options,
  callPackage,
  revision,
  ...
}:
let
  buildBunPackage = callPackage ../pkgs/bun/build-package.nix { };
  siteSources =
    lib.trivial.pipe
      [
        ./site/dist
        ./site/node_modules
        ./site/.options-json-result
        ./site/public/options.json
        ./site/public/nixcord-logo.svg
        ./site/public/nixcord-social-preview.png
        ./site/public/nixcord-social-preview.svg
      ]
      [
        (map lib.fileset.maybeMissing)
        lib.fileset.unions
        (lib.fileset.difference ./site)
      ];
in
buildBunPackage (finalAttrs: {
  pname = "nixcord-docs";
  version = revision;

  src = lib.fileset.toSource {
    root = ./..;
    fileset = lib.fileset.unions [
      ../modules/plugins/parse-rules.json
      ../modules/plugins/schema/converter.json
      ../pkgs/sunbird/plugins/catalog.json
      # The generator project already includes workspace manifests and TS config
      (import ../pkgs/generate-options/filesets.nix { inherit lib; }).project
      siteSources
    ];
  };

  bunDeps = callPackage ../pkgs/generate-options/node-modules.nix { };
  buildPhase = ''
    runHook preBuild
    bun run --bun docs:build
    runHook postBuild
  '';
  env.NIXCORD_REVISION = finalAttrs.version;

  installPhase = ''
    runHook preInstall
    dest="$out/share/doc/nixcord"
    mkdir --parents "$dest"
    cp --recursive docs/site/dist/. "$dest/"
    cp ${nixcord-options}/share/doc/nixos/options.json "$dest/options.json"
    runHook postInstall
  '';
})
