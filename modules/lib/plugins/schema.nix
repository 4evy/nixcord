{ lib }:
let
  isPluginEnabled =
    pluginConfig:
    builtins.isAttrs pluginConfig && (pluginConfig.enable or pluginConfig.enabled or false) == true;

  settingsPath = lib.lists.concatMap (name: [
    "settings"
    name
  ]);

  schemaHasOptionPath =
    schema: path:
    let
      plugin = schema.${builtins.head path} or null;
      settingPath = builtins.tail path;
    in
    plugin != null
    && (
      settingPath == [ "enable" ]
      || (settingPath != [ ] && lib.attrsets.attrByPath (settingsPath settingPath) null plugin != null)
    );

  # Filtering and migration checks only need names and nesting, not defaults
  paths = import ../../plugins/schema/schema.nix;
  sharedPlugins = paths.shared;
  vencordPlugins = paths.vencord;
  equicordPlugins = paths.equicord;

  # Filtering and migration must agree on which settings belong to a client
  clientSchemas = {
    vencord = lib.attrsets.recursiveUpdate sharedPlugins vencordPlugins;
    equicord = lib.attrsets.recursiveUpdate sharedPlugins equicordPlugins;
  };
  clientSchemaFor = client: clientSchemas.${client} or sharedPlugins;
  clientHasOptionPath = client: schemaHasOptionPath (clientSchemaFor client);

  # Compatibility checks cover the clients whose mod config we manage
  # Dorion's browser bootstrap is handled separately by migration callers
  getEnabledClients =
    cfg:
    lib.trivial.pipe
      {
        vencord = cfg.vesktop.enable;
        equicord = cfg.equibop.enable;
      }
      [
        (lib.attrsets.filterAttrs (
          client: standaloneEnabled:
          (cfg.discord.electron.enable && cfg.discord.electron.clientMod == client)
          || (cfg.legcord.enable && cfg.legcord.clientMod == client)
          || standaloneEnabled
          || (cfg.goofcord.enable && cfg.goofcord.clientMod == client)
          || (cfg.browser.enable && cfg.browser.client == client)
        ))
        lib.attrsets.attrNames
      ];

in
{
  inherit
    isPluginEnabled
    settingsPath
    schemaHasOptionPath
    sharedPlugins
    vencordPlugins
    equicordPlugins
    clientSchemaFor
    clientHasOptionPath
    getEnabledClients
    ;
}
