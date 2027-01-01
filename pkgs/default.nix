{
  pkgs,
  revision ? "main",
}:
let
  inherit (pkgs) callPackage lib;

  availableOnHost = lib.meta.availableOn pkgs.stdenv.hostPlatform;
  patchTools = callPackage ./discord/patching { };
  mods = {
    vencord = callPackage ./vencord { };
    equicord = callPackage ./equicord { };
    moonlight = callPackage ./moonlight { };
    openasar = pkgs.openasar.overrideAttrs (
      finalAttrs: old: {
        passthru = (old.passthru or { }) // {
          patched = callPackage ./discord/patching/openasar { openasar = finalAttrs.finalPackage; };
        };
      }
    );
  };
  discord = callPackage ./discord (mods // { inherit patchTools; });
  phoenix = callPackage ./discord/phoenix { sunbird = null; };
  sunbird = callPackage ./sunbird { };
  equicord-phoenix = callPackage ./equicord/phoenix.nix { };
  phoenixPackages = {
    discord-phoenix = phoenix;
  }
  // lib.attrsets.mapAttrs' (
    channel: package: lib.attrsets.nameValuePair "discord-phoenix-${channel}" package
  ) phoenix.channels;
  generate = callPackage ./generate-options { };
  docs = callPackage ../docs { inherit generate revision; };
in
mods
// {
  inherit generate;

  discord-patch-tools = patchTools;
  docs-json = docs.json;
}
// lib.attrsets.optionalAttrs (availableOnHost (callPackage ./discord/metadata.nix { })) (
  lib.attrsets.genAttrs' (import ./discord/common.nix { inherit lib; }).releases (
    { branch, pname, ... }:
    lib.attrsets.nameValuePair pname discord.branches.${branch}
  )
)
// lib.attrsets.filterAttrs (_: availableOnHost) (
  {
    inherit docs equicord-phoenix sunbird;
    discord-phoenix-equicord = phoenix.override { equicordPhoenix = equicord-phoenix; };
    discord-phoenix-sunbird = phoenix.override { inherit sunbird; };
  }
  // phoenixPackages
  // lib.attrsets.mapAttrs' (
    name: package: lib.attrsets.nameValuePair "${name}-patched" package.patched
  ) phoenixPackages
)
// lib.attrsets.optionalAttrs (pkgs ? goofcord) {
  goofcord = callPackage ./goofcord { };
}
