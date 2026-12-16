{ testLib, lib }:

let
  inherit (testLib.assertions) hmMessages hmWarnings;
in
{
  "mutual exclusivity failure explains the conflict" =
    let
      messages = hmMessages {
        enable = true;
        discord.vencord.enable = true;
        discord.equicord.enable = true;
      };
    in
    assert builtins.any (message: lib.strings.hasInfix "mutually exclusive" message) messages;
    true;

  "legcord cannot bundle vencord and equicord together" =
    let
      messages = hmMessages {
        enable = true;
        legcord = {
          enable = true;
          vencord.enable = true;
          equicord.enable = true;
        };
      };
    in
    assert builtins.any (
      message:
      lib.strings.hasInfix "legcord.vencord.enable" message
      && lib.strings.hasInfix "mutually exclusive" message
    ) messages;
    true;

  "goofcord requires an available package" =
    let
      messages = hmMessages {
        enable = true;
        goofcord = {
          enable = true;
          package = null;
        };
      };
    in
    assert builtins.any (
      message: lib.strings.hasInfix "goofcord.package" message && lib.strings.hasInfix "non-null" message
    ) messages;
    true;

  "goofcord settings assets must be an attribute set" =
    let
      messages = hmMessages {
        enable = true;
        goofcord = {
          enable = true;
          package = testLib.pkgs.runCommandLocal "goofcord-assets-stub" { } "mkdir $out" // {
            src = testLib.pkgs.emptyDirectory;
          };
          settings.assets = [ "https://example.invalid/not-an-attribute-set.js" ];
        };
      };
    in
    assert builtins.any (
      message:
      lib.strings.hasInfix "goofcord.settings.assets" message
      && lib.strings.hasInfix "attribute set" message
    ) messages;
    true;

  "goofcord settings asset values must be strings" =
    let
      messages = hmMessages {
        enable = true;
        goofcord = {
          enable = true;
          package = testLib.pkgs.runCommandLocal "goofcord-asset-value-stub" { } "mkdir $out" // {
            src = testLib.pkgs.emptyDirectory;
          };
          settings.assets.Invalid = 42;
        };
      };
    in
    assert builtins.any (
      message:
      lib.strings.hasInfix "goofcord.settings.assets values" message
      && lib.strings.hasInfix "paths or URLs" message
    ) messages;
    true;

  "an empty selection warns and has no activation or package side effects" =
    let
      config = testLib.eval.hm { enable = true; };
    in
    assert builtins.any (lib.strings.hasInfix "no client is enabled") config.warnings;
    assert config.home.packages == [ ];
    assert config.home.activation == { };
    assert config.home.file == { };
    true;

  "unmodded clients, config-only clients and browser targets are intentional" =
    builtins.all (target: hmWarnings ({ enable = true; } // target) == [ ])
      [
        { discord.electron.enable = true; }
        { discord.phoenix.enable = true; }
        {
          discord.electron = {
            enable = true;
            installPackage = false;
          };
        }
        { browser.enable = true; }
        { vesktop.enable = true; }
      ];

  "legacy mod selection preserves implicit Electron until explicitly disabled" =
    let
      old = {
        enable = true;
        discord.vencord.enable = true;
      };
      before = testLib.eval.hm old;
      disabled = testLib.eval.hm (lib.attrsets.recursiveUpdate old { discord.enable = false; });
    in
    assert before.home.activation ? vencord-settings;
    assert builtins.any (lib.strings.hasInfix "discord.electron.enable") before.warnings;
    assert builtins.any (lib.strings.hasInfix "discord.electron.clientMod") before.warnings;
    assert disabled.home.activation == { } && disabled.home.packages == [ ];
    true;

  "a selected runtime must belong to its client" =
    builtins.all (target: !(builtins.tryEval target.clientMod).success)
      (
        let
          cfg =
            (testLib.eval.hm {
              enable = true;
              discord.electron.clientMod = "sunbird";
              discord.phoenix.clientMod = "vencord";
              legcord.clientMod = "sunbird";
            }).programs.nixcord;
        in
        [
          cfg.discord.electron
          cfg.discord.phoenix
          cfg.legcord
        ]
      );

  "unused native plugin settings warn without enabling Phoenix" =
    let
      config = testLib.eval.hm {
        enable = true;
        browser.enable = true;
        config.plugins.sunbird.call-timer.enable = true;
      };
    in
    assert config.home.packages == [ ] && config.home.activation == { };
    assert builtins.any (lib.strings.hasInfix "Sunbird settings") config.warnings;
    true;

  "multiple Discord branches require distinct config directories" =
    let
      messages = hmMessages {
        enable = true;
        discord.electron = {
          enable = true;
          branches = [
            "canary"
            "stable"
          ];
          configDir = "/home/testuser/.config/discord";
        };
      };
    in
    assert builtins.any (
      message:
      lib.strings.hasInfix "multiple branches to the same Discord config directory" message
      && lib.strings.hasInfix "/home/testuser/.config/discord" message
    ) messages;
    true;
}
