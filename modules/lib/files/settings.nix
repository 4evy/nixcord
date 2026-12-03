{ lib }:
let
  inherit (import ../discord.nix { inherit lib; }) disabledUpdateSettings;

  mkSettingsFiles =
    {
      pkgs,
      cfg,
      normalizeModConfig,
      vencordFullConfig,
      equicordFullConfig,
      vesktopFullConfig,
      equibopFullConfig,
    }:
    let
      jsonFormat = pkgs.formats.json { };
      optionalJson = name: value: if value == { } then null else jsonFormat.generate name value;
      desktopSettings = name: normalized: {
        "${name}SettingsFile" = jsonFormat.generate "${name}-settings.json" normalized;
        "${name}ClientSettingsFile" = optionalJson "${name}-client-settings.json" cfg.${name}.settings;
        "${name}StateFile" = optionalJson "${name}-state.json" cfg.${name}.state;
      };
    in
    {
      vencordSettingsFile = jsonFormat.generate "settings.json" (
        normalizeModConfig.vencord vencordFullConfig
      );
      equicordSettingsFile = jsonFormat.generate "equicord-settings.json" (
        normalizeModConfig.equicord equicordFullConfig
      );
      discordSettingsFile =
        if cfg.discord.settings == { } then
          null
        else
          jsonFormat.generate "discord-settings.json" (cfg.discord.settings // disabledUpdateSettings);
    }
    // desktopSettings "vesktop" (normalizeModConfig.vencord vesktopFullConfig)
    // desktopSettings "equibop" (normalizeModConfig.equicord equibopFullConfig);

  mkThemeFile =
    { pkgs }:
    name: value:
    if builtins.isPath value || lib.strings.isStorePath value then
      value
    else
      pkgs.writeText "theme-${name}.css" value;
in
{
  inherit mkSettingsFiles mkThemeFile;
}
