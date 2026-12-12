{ lib }:
let
  isPluginEnabled =
    pluginConfig:
    builtins.isAttrs pluginConfig && (pluginConfig.enable or pluginConfig.enabled or false) == true;

  schemaHasOptionPath =
    schema: path:
    let
      plugin = schema.${builtins.head path} or null;
      settingPath = builtins.tail path;
      schemaPath = lib.lists.concatMap (name: [
        "settings"
        name
      ]) settingPath;
    in
    plugin != null
    && (
      settingPath == [ "enable" ]
      || (settingPath != [ ] && lib.attrsets.attrByPath schemaPath null plugin != null)
    );

  # Filtering and migration checks only need names and nesting, not defaults
  paths = import ../../plugins/schema/schema.nix;
  sharedPlugins = paths.shared;
  vencordPlugins = paths.vencord;
  equicordPlugins = paths.equicord;

  # Filtering and migration must agree on which settings belong to a client
  clientSchemas = {
    vencord = lib.recursiveUpdate sharedPlugins vencordPlugins;
    equicord = lib.recursiveUpdate sharedPlugins equicordPlugins;
  };
  clientSchemaFor = client: clientSchemas.${client} or sharedPlugins;
  clientHasOptionPath = client: schemaHasOptionPath (clientSchemaFor client);

  # Compatibility checks cover the clients whose mod config we manage
  # Dorion's browser bootstrap is handled separately by migration callers
  getEnabledClients =
    cfg:
    lib.attrsets.attrNames (
      lib.attrsets.filterAttrs
        (
          client: standaloneEnabled:
          (cfg.discord.enable && cfg.discord.${client}.enable)
          || (cfg.legcord.enable && cfg.legcord.${client}.enable)
          || standaloneEnabled
          || (cfg.goofcord.enable && cfg.goofcord.clientMod == client)
          || (cfg.browser.enable && cfg.browser.client == client)
        )
        {
          vencord = cfg.vesktop.enable;
          equicord = cfg.equibop.enable;
        }
    );

in
{
  inherit
    isPluginEnabled
    schemaHasOptionPath
    sharedPlugins
    vencordPlugins
    equicordPlugins
    clientSchemaFor
    clientHasOptionPath
    getEnabledClients
    ;
}
