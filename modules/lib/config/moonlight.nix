{
  cfg,
  lib,
  pkgs,
}:
let
  inherit (cfg.moonlight) package settings;
  configured = cfg.config.plugins.moonlight;
  # Moonlight shallow-merges the file over its defaults, replacing extensions
  defaults = lib.attrsets.genAttrs [ "moonbase" "disableSentry" "noTrack" "noHideToken" ] (_: {
    enabled = true;
  });
  typed = lib.attrsets.mapAttrs (
    id: plugin:
    let
      config = builtins.removeAttrs plugin [ "enable" ];
    in
    {
      enabled = plugin.enable or defaults.${id}.enabled or false;
    }
    // lib.attrsets.optionalAttrs (config != { }) { inherit config; }
  ) configured;
  extensions = lib.attrsets.recursiveUpdate (defaults // typed) (settings.extensions or { });

  # Developer paths are searched before manually installed extensions. Keep
  # each selected store path in the JSON closure without copying plugin trees
  catalog = if package ? pluginInfo then package else pkgs.callPackage ../../../pkgs/moonlight { };
  enabled = lib.attrsets.filterAttrs (_: entry: entry == true || entry.enabled or false) extensions;
  closure = builtins.genericClosure {
    startSet = map (key: { inherit key; }) (builtins.attrNames enabled);
    operator = item: map (key: { inherit key; }) (catalog.pluginInfo.${item.key}.dependencies or [ ]);
  };
  paths = lib.lists.concatMap (
    { key }:
    lib.lists.optional (catalog.plugins ? ${key}) (toString catalog.plugins.${key})
  ) closure;
  values =
    settings
    // {
      inherit extensions;
    }
    // lib.attrsets.optionalAttrs (paths != [ ]) {
      devSearchPaths = paths ++ (settings.devSearchPaths or [ ]);
    };
in
if configured == { } && settings == { } then
  null
else
  (pkgs.formats.json { }).generate "moonlight.json" values
