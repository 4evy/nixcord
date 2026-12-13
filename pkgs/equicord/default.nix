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
  version = "2026-12-05-unstable-2026-12-12";
  src = fetchFromGitHub {
    owner = "Equicord";
    repo = "Equicord";
    rev = "09159f4389993358e59238000783df574d0d1f45";
    hash = "sha256-NjIq3VDNxTE43mJ4UxYqPm7mebYtt0CdxJevkE4lZQ0=";
  };
  patches = [ ./equicord-content-warning-settings.patch ];
  bunDepsHash = "sha256-hJ6DkXB47rtWxuGFz57ZzL+jjaET6wktZhfRQ8+g95I=";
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
