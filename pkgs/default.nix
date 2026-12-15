{
  pkgs,
  revision ? "main",
}:
let
  inherit (pkgs) callPackage lib;

  inherit (import ./discord/common.nix { inherit lib; }) releases;
  availableOnHost = lib.meta.availableOn pkgs.stdenv.hostPlatform;
  phoenix = callPackage ./discord/phoenix { sunbird = null; };
  phoenixChannels = [
    "canary"
    "development"
    "ptb"
    "stable"
  ];
  generate = callPackage ./generate-options { };
  docs = callPackage ../docs { inherit generate revision; };
in
{
  inherit (pkgs) openasar;
  inherit generate;

  discord-patch-tools = callPackage ./discord/patching { };

  vencord = callPackage ./vencord { };
  equicord = callPackage ./equicord { };
  docs-json = docs.json;
}
// lib.optionalAttrs (availableOnHost (callPackage ./discord/metadata.nix { })) (
  lib.genAttrs' releases (
    { branch, pname, ... }:
    lib.nameValuePair pname (
      callPackage ./discord {
        inherit branch;
        inherit (pkgs) openasar;
      }
    )
  )
)
// lib.attrsets.filterAttrs (_: availableOnHost) (
  {
    inherit docs;
    discord-phoenix = phoenix;
    discord-phoenix-patched = phoenix.override { withPatches = true; };
    sunbird = callPackage ./sunbird { };
  }
  // lib.attrsets.mergeAttrsList (
    map (channel: {
      "discord-phoenix-${channel}" = phoenix.override { inherit channel; };
      "discord-phoenix-${channel}-patched" = phoenix.override {
        inherit channel;
        withPatches = true;
      };
    }) phoenixChannels
  )
)
// lib.optionalAttrs (pkgs ? goofcord) {
  goofcord = callPackage ./goofcord { };
}
