{ testLib }:

let
  inherit (testLib) lib;
in
{
  "dorion config uses snake case and lets extraSettings override generated values" =
    let
      config = testLib.eval.hm {
        enable = true;
        dorion = {
          enable = true;
          startMaximized = true;
          disableHardwareAccel = true;
          extraSettings = {
            autoupdate = true;
            start_maximized = false;
            regression_setting = "kept";
          };
        };
      };
      cfg = config.programs.nixcord;
      dorionJson = testLib.output.homeFileSource config "${cfg.dorion.configDir}/config.json";
    in
    ''
      ${testLib.output.json dorionJson ''
        .autoupdate == true
        and .start_maximized == false
        and .disable_hardware_accel == true
        and .regression_setting == "kept"
        and (. | has("extra_settings") | not)
      ''}
    '';

  "legcord settings add enabled bundles without discarding user values" =
    let
      config = testLib.eval.hm {
        enable = true;
        legcord = {
          enable = true;
          clientMod = "vencord";
          settings = {
            mods = [ "shelter" ];
            noBundleUpdates = [ "shelter" ];
            channel = "canary";
          };
        };
      };
      settingsJson = testLib.output.homeActivationSource config "legcord-settings";
    in
    ''
      ${testLib.output.json settingsJson ''.channel == "canary" and .doneSetup == true and .mods == ["shelter", "vencord"] and .noBundleUpdates == ["shelter", "vencord"]''}
    '';

  "installPackage controls the Home Manager package list" =
    let
      config = testLib.eval.hm {
        enable = true;
        discord.electron.enable = true;
        discord.electron.installPackage = false;
        vesktop = {
          enable = true;
          installPackage = true;
        };
        dorion = {
          enable = true;
          installPackage = false;
        };
        legcord = {
          enable = true;
          installPackage = false;
        };
      };
      packages = map toString config.home.packages;
    in
    assert packages == [ (toString config.programs.nixcord.finalPackage.vesktop) ];
    true;

  "development branch selects its config directory and reaches the Discord override" =
    let
      stubDiscordPackage = testLib.pkgs.runCommand "discord-branch-stub" { } "mkdir $out" // {
        passthru.commandLineArgsAsList = true;
        override =
          args:
          testLib.pkgs.runCommand "discord-branch-final-stub" { } "mkdir $out"
          // {
            passthru.overrideArgs = args;
          };
      };
      config = testLib.eval.hm {
        enable = true;
        discord.electron = {
          enable = true;
          package = stubDiscordPackage;
          branches = [ "development" ];
          clientMod = "vencord";
        };
      };
      cfg = config.programs.nixcord;
      overrideArgs = cfg.finalPackage.discord.passthru.overrideArgs;
    in
    assert lib.strings.hasSuffix "/discorddevelopment" (toString cfg.discord.electron.configDir);
    assert overrideArgs.branch == "development";
    assert overrideArgs.withOpenASAR == true;
    assert overrideArgs.withVencord == true;
    assert overrideArgs.vencord != null;
    assert overrideArgs.withEquicord == false;
    assert overrideArgs.equicord == null;
    true;
}
