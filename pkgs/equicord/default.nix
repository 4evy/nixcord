{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
  pname = "equicord";
  version = "2026-12-14-unstable-2026-12-13";
  src = fetchFromGitHub {
    owner = "Equicord";
    repo = "Equicord";
    rev = "19ca8f72b5b98bec4d420d86c77a00f497afc5ff";
    hash = "sha256-7atUv9xLVwEKstT3jKnNgaYGO9Ezd8WUBWnHk7KRIcQ=";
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
