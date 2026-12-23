{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
  pname = "equicord";
  version = "2026-12-15-unstable-2026-12-22";
  src = fetchFromGitHub {
    owner = "Equicord";
    repo = "Equicord";
    rev = "3da8577e4f10acaf1a170c0e4b2bcac9771b7f47";
    hash = "sha256-GAR28Pln+K0UwvCMCRshZNA7OC7uPGtRVQyaOQrjf30=";
  };
  patches = [ ./equicord-content-warning-settings.patch ];
  bunDepsHash = "sha256-JosRsuyFIRtjPO69/q6OyX1hgkWhSrSHHC0Qj4Ezlb8=";
  inherit buildWebExtension;
  bunLock = ./bun.lock;
  # Upstream nests desktop and browser artifacts inside dist/
  browserDir = "dist/browser";
  patcherPath = "desktop/patcher.js";
  meta.homepage = "https://github.com/Equicord/Equicord";
}
