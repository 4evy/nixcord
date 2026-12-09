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
  pname = "vencord";
  version = "1.15.22-unstable-2026-12-08";
  src = fetchFromGitHub {
    owner = "Vendicated";
    repo = "Vencord";
    rev = "d2ca11f59747f1c4fb7c10a3fee62c2ef40186f2";
    hash = "sha256-cpMJLNVFCONAGSRxY7Mq5SLnvzD0pLl4GzqRwunR/ek=";
  };
  bunDepsHash = "sha256-yFwPl8fcKGfSKGKehIpyYyG8dB+Uwys7bag/2JCgjJU=";
  inherit buildWebExtension;
  bunLock = ./bun.lock;
  env = {
    VENCORD_REMOTE = "${finalAttrs.src.owner}/${finalAttrs.src.repo}";
    VENCORD_HASH = finalAttrs.src.rev;
  };
  meta = {
    description = if buildWebExtension then "Vencord web extension" else "Vencord Discord client mod";
    homepage = "https://github.com/Vendicated/Vencord";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.unix;
  };
})
