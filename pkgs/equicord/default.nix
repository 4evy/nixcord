{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
  pname = "equicord";
  version = "2026-12-15-unstable-2026-12-19";
  src = fetchFromGitHub {
    owner = "Equicord";
    repo = "Equicord";
    rev = "978d331602cf39226a3598164afba46dcdda91bb";
    hash = "sha256-6H00xm4VL6u4s+CxbWWFsRPgjIFu+kTLCiFpO+/eF+M=";
  };
  patches = [ ./equicord-content-warning-settings.patch ];
  bunDepsHash = "sha256-hJ6DkXB47rtWxuGFz57ZzL+jjaET6wktZhfRQ8+g95I=";
  inherit buildWebExtension;
  bunLock = ./bun.lock;
  # Upstream nests desktop and browser artifacts inside dist/
  browserDir = "dist/browser";
  patcherPath = "desktop/patcher.js";
  meta.homepage = "https://github.com/Equicord/Equicord";
}
