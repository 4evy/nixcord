{
  pkgs,
  clientPackages,
  useGlobalPkgs,
}:
let
  pinned = if useGlobalPkgs then { } else clientPackages;
in
# A pinned set may omit clients that are unavailable on its platform
{
  discord = pkgs.callPackage ../../pkgs/discord { openasar = pinned.openasar or pkgs.openasar; };
  discord-phoenix = pkgs.callPackage ../../pkgs/discord/phoenix { sunbird = null; };
  equicord-phoenix = pkgs.callPackage ../../pkgs/equicord/phoenix.nix { };
  sunbird = pkgs.callPackage ../../pkgs/sunbird { };
  vencord = pkgs.callPackage ../../pkgs/vencord { };
  equicord = pkgs.callPackage ../../pkgs/equicord { };
  moonlight = pkgs.callPackage ../../pkgs/moonlight { };
  goofcord = if pkgs ? goofcord then pkgs.callPackage ../../pkgs/goofcord { } else null;
}
// pinned
