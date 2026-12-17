{ testLib }:
let
  inherit (testLib) lib pkgs;
  inherit (testLib.output) homeActivationSource json;
  phoenix = clientMod: {
    enable = true;
    discord.phoenix = {
      enable = true;
      inherit clientMod;
      installPackage = false;
    };
  };
  sunbird = plugins: testLib.eval.hm ((phoenix "sunbird") // { config.plugins.sunbird = plugins; });
in
{
  "Sunbird keeps explicit preferences, switch states and custom IDs separate" =
    let
      config = sunbird {
        call-timer.enable = true;
        ctrl-enter-send.enable = false;
        message-latency = {
          threshold = 1.5;
          showBots = false;
        };
        desktop-themes.theme = "file:custom.theme.css";
        custom-plugin.labels = [
          "a"
          "b"
        ];
      };
    in
    assert config.home.packages == [ ];
    assert !(config.home.activation ? disableDiscordUpdates);
    json (homeActivationSource config "sunbird-settings") ''
      . == {enabled:["call-timer"], disabled:["ctrl-enter-send"], settings:{
        "message-latency":{threshold:1.5, showBots:false},
        "desktop-themes":{theme:"file:custom.theme.css"},
        "custom-plugin":{labels:["a","b"]}
      }}
    '';

  "unconfigured native plugins leave writable preferences alone" =
    (sunbird { call-timer.enable = null; }).home.activation == { }
    && (testLib.eval.hm (phoenix "equicord")).home.activation == { };

  "Sunbird validates known types, extra preferences and plugin IDs" =
    builtins.all
      (
        plugins:
        !(builtins.tryEval (
          builtins.deepSeq (sunbird plugins).programs.nixcord.config.plugins.sunbird true
        )).success
      )
      [
        { message-latency.threshold = "slow"; }
        { message-latency.showBots = 1; }
        { anonymise-file-names.method = "unknown"; }
        {
          call-timer.invalid = {
            nested = true;
          };
        }
        { "../custom".enable = true; }
      ];

  "Electron and Sunbird render independent plugin configurations" =
    let
      config = testLib.eval.hm (
        lib.attrsets.recursiveUpdate (phoenix "sunbird") {
          discord.electron = {
            enable = true;
            clientMod = "vencord";
            installPackage = false;
          };
          config.plugins = {
            messageLatency = {
              enable = true;
              latency = 3;
            };
            sunbird.message-latency = {
              enable = true;
              threshold = 1.5;
              newPreference = "kept";
            };
          };
        }
      );
    in
    assert config.warnings == [ ];
    ''
      ${json (homeActivationSource config "vencord-settings") ''
        .plugins.MessageLatency.latency == 3 and (.plugins | has("Sunbird") or has("sunbird") | not)
      ''}
      ${json (homeActivationSource config "sunbird-settings") ''
        .enabled == ["message-latency"] and .settings == {"message-latency":{threshold:1.5,newPreference:"kept"}}
      ''}
    '';

  "native Equicord rejects unknown typed settings" =
    let
      config = testLib.eval.hm (
        (phoenix "equicord")
        // {
          config.plugins.equicordPhoenix.callTimer.unknown = true;
        }
      );
    in
    !(builtins.tryEval config.programs.nixcord.config.plugins.equicordPhoenix).success;

  "native Equicord writes only explicit values with flat raw overrides" =
    let
      config = testLib.eval.hm (
        lib.attrsets.recursiveUpdate (phoenix "equicord") {
          discord.phoenix.equicord.settings."plugins.CallTimer.format" = "stopwatch";
          config.plugins.equicordPhoenix.callTimer = {
            enable = true;
            format = "human";
            showSeconds = false;
          };
        }
      );
    in
    json (homeActivationSource config "equicord-phoenix-settings") ''
      . == {"plugins.CallTimer.enabled":true,"plugins.CallTimer.format":"stopwatch","plugins.CallTimer.showSeconds":false}
    '';

  "legacy Phoenix options migrate without enabling Electron" =
    let
      config = testLib.eval.hm {
        enable = true;
        discord.phoenix = {
          enable = true;
          sunbird.enable = true;
          sunbird.config.plugins.message-latency.threshold = 3;
        };
      };
    in
    assert !(config.home.activation ? disableDiscordUpdates);
    assert builtins.any (lib.strings.hasInfix "config.plugins.sunbird") config.warnings;
    json (homeActivationSource config "sunbird-settings") ''
      .enabled == [] and .settings == {"message-latency":{threshold:3}}
    '';

  "themes.json sets the correct active theme filename" =
    let
      config = testLib.eval.hm {
        enable = true;
        discord.phoenix = {
          enable = true;
          installPackage = false;
          clientMod = "sunbird";
          sunbird.themes.test = {
            file = "/test.theme.css";
            settings.accent_1 = "#ffffff";
          };
        };
        config.plugins.sunbird.desktop-themes = {
          enable = true;
          theme = "file:test.theme.css";
        };
      };
    in
    json (homeActivationSource config "sunbird-theme-settings") ''
      .active == "test.theme.css"
    '';

  "theme settings are distinct" =
    let
      config = testLib.eval.hm {
        enable = true;
        discord.phoenix = {
          enable = true;
          installPackage = false;
          clientMod = "sunbird";
          sunbird.themes = {
            test1 = {
              file = "/test.theme.css";
              settings.accent_1 = "#ffffff";
            };
            test2 = {
              file = "/test.theme.json";
              settings.accent_1 = "#ff0000";
            };
          };
        };
        config.plugins.sunbird.desktop-themes.enable = true;
      };
    in
    json (homeActivationSource config "sunbird-theme-settings") ''
      .settings["test1.theme.css"].accent_1 == "#ffffff" and .settings["test2.theme.json"].accent_1 == "#ff0000"
    '';

  "paths and derivations are coerced by sunbird.themes" =
    let
      config = testLib.eval.hm {
        enable = true;
        discord.phoenix = {
          enable = true;
          installPackage = false;
          clientMod = "sunbird";
          sunbird.themes = {
            test1 = pkgs.writeText "test.theme.css" "";
            test2 = "/test.theme.css";
          };
        };
        config.plugins.sunbird.desktop-themes.enable = true;
      };
      hasTheme =
        file:
        lib.strings.hasSuffix "test.theme.css" (
          testLib.output.homeFileSource config "${config.programs.nixcord.discord.phoenix.sunbird.configDir}/themes/${file}"
        );
    in
    (hasTheme "test1.theme.css") && (hasTheme "test2.theme.css");

  "themes with no settings don't have entries in themes.json" =
    let
      config = testLib.eval.hm {
        enable = true;
        discord.phoenix = {
          enable = true;
          installPackage = false;
          clientMod = "sunbird";
          sunbird.themes = {
            test1 = {
              file = "/test.theme.css";
              settings.accent_1 = "#ffffff";
            };
            test2 = "/test.theme.css";
          };
        };
        config.plugins.sunbird.desktop-themes.enable = true;
      };
    in
    json (homeActivationSource config "sunbird-theme-settings") ''
      .settings | has("test1.theme.css") and (has("test2.theme.css") | not)
    '';

  "themes.json is only set when necessary" =
    let
      config = testLib.eval.hm {
        enable = true;
        discord.phoenix = {
          enable = true;
          installPackage = false;
          clientMod = "sunbird";
          sunbird.themes.test = "/test.theme.css";
        };
        config.plugins.sunbird.desktop-themes = {
          enable = true;
          theme = "file:test.theme.css";
        };
      };
    in
    !(config.home.activation ? sunbird-theme-settings);
}
