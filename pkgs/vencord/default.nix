{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
  pname = "vencord";
  version = "1.15.23-unstable-2026-12-18";
  src = fetchFromGitHub {
    owner = "Vendicated";
    repo = "Vencord";
    rev = "69557744dcd57933f60172bb725d8967eb2b1b9f";
    hash = "sha256-cdekkQd9jmlXsJqjX3jasWRrwVut51/GYXfsZWMgC7A=";
  };
  bunDepsHash = "sha256-yFwPl8fcKGfSKGKehIpyYyG8dB+Uwys7bag/2JCgjJU=";
  inherit buildWebExtension;
  bunLock = ./bun.lock;
  meta.homepage = "https://github.com/Vendicated/Vencord";
}
