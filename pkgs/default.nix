{
  pkgs,
  revision ? "main",
}:
let
  inherit (pkgs) callPackage lib;

  availableOnHost = lib.meta.availableOn pkgs.stdenv.hostPlatform;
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
// lib.filterAttrs (_: availableOnHost) {
  discord-phoenix = callPackage ./discord/phoenix { sunbird = null; };
  discord-phoenix-patched = callPackage ./discord/phoenix {
    sunbird = null;
    withPatches = true;
  };
  sunbird = callPackage ./sunbird { };
}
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
