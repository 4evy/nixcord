{ testLib }:
let
  recursiveUpdate = testLib.lib.attrsets.recursiveUpdate;
in
{
  inherit recursiveUpdate;

  baseConfig = {
    enable = true;
    discord.electron.enable = true;
    discord.electron.clientMod = "vencord";
    configDir = "/home/testuser/.config/Vencord";
    discord.electron.configDir = "/home/testuser/.config/discord";
  };

  vesktopBaseConfig = {
    enable = true;
    vesktop.enable = true;
    vesktop.configDir = "/home/testuser/.config/vesktop";
  };

  discordModSettingsSource =
    config:
    if config.home.activation ? vencord-settings then
      testLib.output.homeActivationSource config "vencord-settings"
    else
      testLib.output.homeActivationSource config "equicord-settings";
}
