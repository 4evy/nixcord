{
  lib,
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
let
  buildClientMod = callPackage ../build-client-mod/build-client-mod.nix { };
in
buildClientMod (finalAttrs: {
  pname = "equicord";
  version = "2026-12-05-unstable-2026-12-08";
  src = fetchFromGitHub {
    owner = "Equicord";
    repo = "Equicord";
    rev = "d4e64e006cc0c6172ff1069b598ddb76d9a94441";
    hash = "sha256-DAy8wFNYT4EAHsZRzT97ceX8XCQ9r+agXxxWC0EJXjo=";
  };
  patches = [ ./equicord-content-warning-settings.patch ];
  bunDepsHash = "sha256-mwaA1pyXAGrlxLNGV5lCtvBRIYJbPXsMHPqmd3uQs9s=";
  inherit buildWebExtension;
  bunLock = ./bun.lock;
  # Upstream nests browser artifacts alongside the desktop build
  browserDir = "dist/browser";
  env = {
    EQUICORD_REMOTE = "${finalAttrs.src.owner}/${finalAttrs.src.repo}";
    EQUICORD_HASH = finalAttrs.src.rev;
  };
  meta = {
    description = if buildWebExtension then "Equicord web extension" else "Equicord Discord client mod";
    homepage = "https://github.com/Equicord/Equicord";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.unix;
  };
})
