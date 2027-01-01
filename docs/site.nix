{
  lib,
  nixcord-options,
  callPackage,
  generate,
  revision,
}:
let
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
(callPackage ../pkgs/bun/build-package.nix { }) (finalAttrs: {
  pname = "nixcord-docs";
  version = revision;

  src = lib.fileset.toSource {
    root = ./..;
    fileset = lib.fileset.unions [
      ../modules/plugins/parse-rules.json
      ../modules/plugins/schema/converter.json
      ../modules/plugins/schema/phoenix.json
      ../nix/cache.conf
      ../pkgs/moonlight/catalog.json
      ../pkgs/sunbird/plugins/catalog.json
      # The generator project already includes workspace manifests and TS config
      generate.filesets.project
      siteSources
    ];
  };

  inherit (generate) bunDeps;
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

  passthru.json = nixcord-options;

  meta.platforms = [
    "x86_64-linux"
    "aarch64-darwin"
  ];
})
