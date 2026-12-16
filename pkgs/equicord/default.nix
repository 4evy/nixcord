{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
  pname = "equicord";
  version = "2026-12-15-unstable-2026-12-16";
  src = fetchFromGitHub {
    owner = "Equicord";
    repo = "Equicord";
    rev = "3237f6c6ee13ee1bd836b38a003d9d58a26276f3";
    hash = "sha256-nh9LcMGk70sdwWVe7K8nxkt6unNkDvdc3+5b8WDAP5s=";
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
