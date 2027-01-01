{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
  pname = "equicord";
  version = "1.15.23.4-unstable-2026-12-31";
  src = fetchFromGitHub {
    owner = "Equicord";
    repo = "Equicord";
    rev = "47f43a596c07a44da8d99e457960f0e705c2e516";
    hash = "sha256-5w6qhxIUmhSk4/Z6KHmRN2TzTj+egOjs9U4OwO6v1kQ=";
  };
  patches = [ ./equicord-content-warning-settings.patch ];
  bunDepsHash = "sha256-gpG/poYjNgWQgOKFmQIPph1J56X8DjST+zp35bVGKxY=";
  inherit buildWebExtension;
  bunLock = ./bun.lock;
  # Upstream nests desktop and browser artifacts inside dist/
  browserDir = "dist/browser";
  patcherPath = "desktop/patcher.js";
  meta.homepage = "https://github.com/Equicord/Equicord";
}
