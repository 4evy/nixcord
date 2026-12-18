{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
  pname = "equicord";
  version = "2026-12-15-unstable-2026-12-18";
  src = fetchFromGitHub {
    owner = "Equicord";
    repo = "Equicord";
    rev = "5e7e680dd4dbfe865069a322565c50440948539d";
    hash = "sha256-XTTH6O9JHc19o+jOnyK25+6qf6hs8N5oAuMMV1pC4Vs=";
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
