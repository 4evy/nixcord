{
  lib,
  parseRules,
  client ? "vencord",
  extraPlugins ? { },
}:
let
  inherit (import ./casing.nix { inherit lib; }) toSnakeCase;

  defaultParseRules = lib.trivial.importJSON ../../plugins/parse-rules.json;

  nameMask = key: lib.attrsets.genAttrs (defaultParseRules.${key} ++ parseRules.${key}) (_: null);
  upperNamesMask = nameMask "upperNames";
  lowerPluginTitlesMask = nameMask "lowerPluginTitles";
  settingRenames = lib.attrsets.recursiveUpdate defaultParseRules.settingRenames parseRules.settingRenames;
  pluginRenames = lib.attrsets.recursiveUpdate (defaultParseRules.pluginRenames or { }) (
    parseRules.pluginRenames or { }
  );

  capitalizeFirst =
    name: lib.strings.toUpper (builtins.substring 0 1 name) + builtins.substring 1 (-1) name;

  specialRenames = {
    enable = "enabled";
    tagSettings = "tagSettings";
    # The pinned clients use different names for the browser RPC plugin
    webRichPresence = if client == "equicord" then "WebRichPresence" else "WebRichPresence (arRPC)";
    _24hTime = "24h Time";
  };

  # mkNormalizeName :: string -> (string -> value -> string)
  # Convert Nix option names to upstream JSON keys using the current plugin
  # or settings context and the configured rename rules
  mkNormalizeName =
    context:
    let
      contextRenames = settingRenames.${context} or { };
      pluginContext = context == "plugins";
    in
    name: value:
    let
      specialName = specialRenames.${name} or null;
      renamedSetting = contextRenames.${name} or null;
      pluginRename = pluginRenames.${name} or null;
    in
    if specialName != null then
      specialName
    else if renamedSetting != null then
      renamedSetting
    else if pluginContext && pluginRename != null then
      pluginRename
    else if builtins.hasAttr name upperNamesMask then
      lib.strings.toUpper (toSnakeCase name)
    else if builtins.hasAttr name lowerPluginTitlesMask then
      name
    # Partial overrides of a user plugin may omit the global enable key
    else if
      pluginContext && builtins.isAttrs value && (value ? enable || extraPlugins ? ${name}.enable)
    then
      capitalizeFirst name
    else
      name;

  # mkVencordCfgInner :: string -> attrset -> attrset
  # Recursively transforms Nix option names to their JSON counterparts
  mkVencordCfgInner =
    context: cfg:
    let
      normalizeName = mkNormalizeName context;
    in
    lib.attrsets.mapAttrs' (
      name: value:
      lib.attrsets.nameValuePair (normalizeName name value) (
        if builtins.isAttrs value then mkVencordCfgInner name value else value
      )
    ) cfg;
in
{
  pluginName = name: mkNormalizeName "plugins" name { enable = true; };
  mkVencordCfg = mkVencordCfgInner "";
}
