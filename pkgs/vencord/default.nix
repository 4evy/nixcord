{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
  pname = "vencord";
  version = "1.15.22-unstable-2026-12-13";
  src = fetchFromGitHub {
    owner = "Vendicated";
    repo = "Vencord";
    rev = "a27255465f7c22389c6347a666dce4d70153e520";
    hash = "sha256-4y7Mm00mZXm76rScR35XFLNsfYLvIoBkrUn4H13Hq/8=";
  };
  bunDepsHash = "sha256-yFwPl8fcKGfSKGKehIpyYyG8dB+Uwys7bag/2JCgjJU=";
  inherit buildWebExtension;
  bunLock = ./bun.lock;
  meta.homepage = "https://github.com/Vendicated/Vencord";
}
