{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
  pname = "equicord";
  version = "2026-12-14-unstable-2026-12-15";
  src = fetchFromGitHub {
    owner = "Equicord";
    repo = "Equicord";
    rev = "d936b4a82efa719eb5527f5157de77ec23e26814";
    hash = "sha256-dBSvk46GObPtsRsseoXfJOEOr6PFDPdy7Rs2tRpb7Pw=";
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
