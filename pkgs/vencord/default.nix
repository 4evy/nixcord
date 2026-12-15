{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
  pname = "vencord";
  version = "1.15.22-unstable-2026-12-12";
  src = fetchFromGitHub {
    owner = "Vendicated";
    repo = "Vencord";
    rev = "7d6d15f29979cd557232362909290060dbc22cdc";
    hash = "sha256-3A1aV/3CHvabRc8+z43cW4NPAMoY4Dau30YxEg7zKHg=";
  };
  bunDepsHash = "sha256-yFwPl8fcKGfSKGKehIpyYyG8dB+Uwys7bag/2JCgjJU=";
  inherit buildWebExtension;
  bunLock = ./bun.lock;
  meta.homepage = "https://github.com/Vendicated/Vencord";
}
