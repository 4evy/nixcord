{ pkgs }:

let
  testLib = import ./lib { inherit pkgs; };
  config = testLib.eval.darwin {
    enable = true;
    discord.electron.enable = true;
    discord.electron.clientMod = "vencord";
    dorion.enable = true;
  };
  inherit (config.system) activationScripts;
  applications = activationScripts.applications.text;
in
testLib.run.tests "darwin-activation-stage-test" {
  "Nixcord manages mod settings without rewriting profiles or copying previous releases" =
    !(testLib.lib.strings.hasInfix "SKIP_HOST_UPDATE" applications)
    && !(testLib.lib.strings.hasInfix "discorddevelopment" applications)
    && testLib.lib.strings.hasInfix "Vencord/settings/settings.json" applications
    && testLib.lib.strings.hasInfix "sudo --user=testuser" applications;

  "Dorion activation runs in nix-darwin's applications stage" =
    testLib.lib.strings.hasInfix "VencordSettings" applications;

  "The module does not create activation stages ignored by nix-darwin" =
    !(activationScripts ? disableDiscordUpdates)
    && !(activationScripts ? fixDiscordModules)
    && !(activationScripts ? setupDorionVencordSettings);
}
