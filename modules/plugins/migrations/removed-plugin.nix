# mkRemovedPluginModule :: string -> NixOS module
#
# Generates a backward-compatible shim for a plugin that was removed
# upstream. The shim accepts (and ignores) the old option, and emits a
# warning when the user still has `enable = true`.
{ pluginName }:
{ config, lib, ... }:
let
  inherit (import ../../lib/plugins/plugins.nix { inherit lib; }) isPluginEnabled;
in
{
  options.programs.nixcord.config.plugins.${pluginName} = lib.options.mkOption {
    type = lib.types.anything;
    default = { };
    visible = false;
    description = "REMOVED: Plugin '${pluginName}' was removed upstream.";
  };
  config.warnings =
    lib.lists.optional (isPluginEnabled config.programs.nixcord.config.plugins.${pluginName})
      "Plugin '${pluginName}' has been removed upstream. Please remove it from your configuration. This shim will be removed soon.";
}
