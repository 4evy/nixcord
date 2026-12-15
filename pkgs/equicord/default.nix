{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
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
  # Upstream nests desktop and browser artifacts inside dist/
  browserDir = "dist/browser";
  patcherPath = "desktop/patcher.js";
  meta.homepage = "https://github.com/Equicord/Equicord";
}
