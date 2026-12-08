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
  version = "1.15.21-unstable-2026-12-05";
  src = fetchFromGitHub {
    owner = "Vendicated";
    repo = "Vencord";
    rev = "cc016948815d3eec824860949d1a53d7d428a807";
    hash = "sha256-VQby2QDQ7qu3d0AbOzq1APieWyZhawLNeHfuxYJrAMc=";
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
