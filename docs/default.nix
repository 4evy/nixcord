{
  pkgs,
  revision ? "main",
  ...
}:
let
  inherit (pkgs.callPackage ./options-doc.nix { inherit revision; }) optionsJSON;
in
{
  html = pkgs.callPackage ./site.nix {
    nixcord-options = optionsJSON;
    inherit revision;
  };
  json = optionsJSON;
}
