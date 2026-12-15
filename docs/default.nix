{
  callPackage,
  generate ? callPackage ../pkgs/generate-options { },
  revision ? "main",
}:
callPackage ./site.nix {
  inherit generate revision;
  nixcord-options = (callPackage ./options-doc.nix { inherit revision; }).optionsJSON;
}
