{ testLib, lib }:

let
  inherit (testLib.assertions) hmWarnings;
in
{
  "renamed target plugin is not deprecated" =
    let
      warnings = hmWarnings {
        enable = true;
        discord.electron.enable = true;
        discord.electron.clientMod = "vencord";
        config.plugins.userMessagesPronouns.enable = true;
      };
    in
    assert warnings == [ ];
    true;

  "same-name active plugin rename is not deprecated" =
    let
      warnings = hmWarnings {
        enable = true;
        discord.electron.enable = true;
        discord.electron.clientMod = "vencord";
        config.plugins.petpet.enable = true;
      };
    in
    assert warnings == [ ];
    true;

  "deprecated discord branch option warns with its replacement" =
    let
      warnings = hmWarnings {
        enable = true;
        discord = {
          branch = "canary";
          vencord.enable = true;
        };
      };
    in
    assert builtins.any (message: lib.strings.hasInfix "discord.branch" message) warnings;
    assert builtins.any (message: lib.strings.hasInfix "has been changed to" message) warnings;
    assert builtins.any (message: lib.strings.hasInfix "discord.electron.branches" message) warnings;
    true;

  "canonical discord branches option does not emit branch deprecation warning" =
    let
      warnings = hmWarnings {
        enable = true;
        discord.electron = {
          enable = true;
          branches = [ "canary" ];
          clientMod = "vencord";
        };
      };
    in
    assert !(builtins.any (message: lib.strings.hasInfix "discord.branch" message) warnings);
    true;

  "deprecated typed plugin name warns with replacement" =
    let
      warnings = hmWarnings {
        enable = true;
        discord.electron.enable = true;
        discord.electron.clientMod = "vencord";
        config.plugins.PronounDB.enable = true;
      };
    in
    assert builtins.any (message: lib.strings.hasInfix "PronounDB" message) warnings;
    assert builtins.any (message: lib.strings.hasInfix "userMessagesPronouns" message) warnings;
    true;

  "deprecated normalized plugin name warns with replacement" =
    let
      warnings = hmWarnings {
        enable = true;
        discord.electron.enable = true;
        discord.electron.clientMod = "vencord";
        config.plugins.oneko.enable = true;
      };
    in
    assert builtins.any (message: lib.strings.hasInfix "oneko" message) warnings;
    assert builtins.any (message: lib.strings.hasInfix "cursorBuddy" message) warnings;
    true;

  "legacy acronym typed plugin name warns with replacement" =
    let
      warnings = hmWarnings {
        enable = true;
        discord.electron.enable = true;
        discord.electron.clientMod = "vencord";
        config.plugins.ClearURLs.enable = true;
      };
    in
    assert builtins.length warnings == 1;
    assert builtins.any (message: lib.strings.hasInfix "ClearURLs" message) warnings;
    assert builtins.any (message: lib.strings.hasInfix "clearUrls" message) warnings;
    true;

  "canonical acronym typed plugin name does not warn" =
    let
      warnings = hmWarnings {
        enable = true;
        discord.electron.enable = true;
        discord.electron.clientMod = "vencord";
        config.plugins.clearUrls.enable = true;
      };
    in
    assert warnings == [ ];
    true;

  "deprecated freeform plugin name warns" =
    let
      warnings = hmWarnings {
        enable = true;
        discord.electron.enable = true;
        discord.electron.clientMod = "vencord";
        extraConfig.plugins.PronounDB.enable = true;
      };
    in
    assert builtins.any (message: lib.strings.hasInfix "PronounDB" message) warnings;
    true;

  "non-attribute freeform plugin values are ignored safely" =
    let
      warnings = hmWarnings {
        enable = true;
        discord.electron.enable = true;
        discord.electron.clientMod = "vencord";
        extraConfig.plugins.PronounDB = true;
      };
    in
    assert warnings == [ ];
    true;

  "deprecated freeform upstream plugin name warns with normalized replacement" =
    let
      warnings = hmWarnings {
        enable = true;
        discord.electron.enable = true;
        discord.electron.clientMod = "vencord";
        extraConfig.plugins.Oneko.enable = true;
      };
    in
    assert builtins.any (message: lib.strings.hasInfix "Oneko" message) warnings;
    assert builtins.any (message: lib.strings.hasInfix "cursorBuddy" message) warnings;
    true;

  "client-specific settings do not hide a deprecated global enable" =
    let
      warnings = hmWarnings {
        enable = true;
        discord.electron.enable = true;
        discord.electron.clientMod = "vencord";
        extraConfig.plugins.PronounDB.enable = true;
        vencordConfig.plugins.PronounDB.regressionSetting = true;
      };
    in
    assert builtins.any (message: lib.strings.hasInfix "PronounDB" message) warnings;
    true;

}
