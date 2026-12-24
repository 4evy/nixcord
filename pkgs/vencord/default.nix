{
  callPackage,
  fetchFromGitHub,
  buildWebExtension ? false,
}:
(callPackage ../build-client-mod/build-client-mod.nix { }) {
  pname = "vencord";
  version = "1.15.23-unstable-2026-12-24";
  src = fetchFromGitHub {
    owner = "Vendicated";
    repo = "Vencord";
    rev = "39263b01c71bc93d0c31dab5df4d28dfc99f29aa";
    hash = "sha256-00mWA/0j2aoosRoN1Omurl6t1Ym1p/Ut+43f3OVy3OU=";
  };
  bunDepsHash = "sha256-BauMDKcBfdFXqf1ZJ1+eN0m3VLsplyaGVspq4L4+gd8=";
  inherit buildWebExtension;
  bunLock = ./bun.lock;
  meta.homepage = "https://github.com/Vendicated/Vencord";
}
