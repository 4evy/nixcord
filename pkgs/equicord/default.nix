{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
  pname = "equicord";
  version = "2026-12-15-unstable-2026-12-15";
  src = fetchFromGitHub {
    owner = "Equicord";
    repo = "Equicord";
    rev = "7b12be6202736ac74409e108c7073fb642f818d3";
    hash = "sha256-NtSsw9cwvT9Ta1BndRyLJsvNWAhMffyjbxX8RuW795w=";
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
