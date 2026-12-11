{
  pkgs,
  revision ? "main",
}:
let
  inherit (pkgs) callPackage lib;

  availableOnHost = lib.meta.availableOn pkgs.stdenv.hostPlatform;
  phoenix = callPackage ./discord/phoenix { sunbird = null; };
  phoenixChannels = [
    "canary"
    "development"
    "ptb"
    "stable"
  ];
  docsArtifacts = import ../docs {
    inherit pkgs revision;
  };
in
{
  inherit (pkgs) openasar;

  discord-patch-tools = callPackage ./discord/patching { };

  vencord = callPackage ./vencord { };
  equicord = callPackage ./equicord { };
  generate = callPackage ./generate-options { };
  docs-json = docsArtifacts.json;
}
// lib.optionalAttrs (availableOnHost (callPackage ./discord/metadata.nix { })) (
  lib.mapAttrs (_: args: callPackage ./discord ({ inherit (pkgs) openasar; } // args)) {
    discord = { };
    discord-ptb.branch = "ptb";
    discord-canary.branch = "canary";
    discord-development.branch = "development";
  }
)
// lib.attrsets.filterAttrs (_: availableOnHost) (
  {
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
//
  lib.optionalAttrs
    (lib.elem pkgs.stdenv.hostPlatform.system [
      "x86_64-linux"
      "aarch64-darwin"
    ])
    {
      docs = docsArtifacts.html;
    }
// lib.optionalAttrs (pkgs ? goofcord) {
  goofcord = callPackage ./goofcord { };
}
