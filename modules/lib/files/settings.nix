{ lib }:
let
  inherit (import ../discord.nix { inherit lib; }) legacyUpdateSettings;

  mkSettingsFiles =
    {
      pkgs,
      cfg,
      fullConfigs,
      legacyDiscord,
    }:
    let
      inherit (fullConfigs)
        vencordFullConfig
        equicordFullConfig
        vesktopFullConfig
        equibopFullConfig
        ;
      jsonFormat = pkgs.formats.json { };
      optionalJson = name: value: if value == { } then null else jsonFormat.generate name value;
      desktopSettings = name: normalized: {
        "${name}SettingsFile" = jsonFormat.generate "${name}-settings.json" normalized;
        "${name}ClientSettingsFile" = optionalJson "${name}-client-settings.json" cfg.${name}.settings;
        "${name}StateFile" = optionalJson "${name}-state.json" cfg.${name}.state;
      };
    in
    {
      vencordSettingsFile = jsonFormat.generate "settings.json" vencordFullConfig;
      equicordSettingsFile = jsonFormat.generate "equicord-settings.json" equicordFullConfig;
      discordSettingsFile =
        if cfg.discord.electron.settings == { } then
          null
        else
          jsonFormat.generate "discord-settings.json" (
            cfg.discord.electron.settings // lib.attrsets.optionalAttrs legacyDiscord legacyUpdateSettings
          );
    }
    // desktopSettings "vesktop" vesktopFullConfig
    // desktopSettings "equibop" equibopFullConfig;

  mkThemeFile =
    { pkgs }:
    name: value:
    if
      builtins.isPath value
      || lib.strings.isStorePath value
      || lib.strings.hasPrefix "${builtins.storeDir}/" (toString value)
    then
      value
    else
      pkgs.writeText (lib.strings.sanitizeDerivationName "theme-${name}.css") value;
in
{
  inherit mkSettingsFiles mkThemeFile;
}
