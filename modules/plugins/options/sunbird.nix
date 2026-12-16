{
  lib,
  options,
  validateNames,
}:
let
  catalog = (lib.trivial.importJSON ../../../pkgs/sunbird/plugins/catalog.json).plugins;
  schema = lib.trivial.importJSON ../schema/sunbird.json;
  settingTypes = {
    inherit (lib.types) bool str number;
    strings = lib.types.listOf lib.types.str;
  };
  preference =
    _: spec:
    lib.options.mkOption {
      type = if spec.type == "enum" then lib.types.enum spec.values else settingTypes.${spec.type};
      description =
        spec.description
        + lib.strings.optionalString (
          spec ? default
        ) " (upstream default: `${builtins.toJSON spec.default}`)";
    };
  plugin =
    settings:
    lib.types.submodule {
      freeformType = lib.types.attrsOf (lib.types.oneOf (builtins.attrValues settingTypes));
      options = lib.attrsets.mapAttrs preference settings // {
        enable = lib.options.mkOption {
          type = lib.types.nullOr lib.types.bool;
          default = null;
          description = ''
            Set to true to bundle and enable this plugin, false to disable it,
            or null to leave its upstream state alone. Custom bundles are
            included independently of this switch.
          '';
        };
      };
    };
  # Declaring a setting makes it discoverable, not an instruction to write it
  defined = declarations: lib.attrsets.filterAttrs (name: _: declarations.${name}.isDefined or true);
  declared = options.programs.nixcord.config.plugins.sunbird.valueMeta.configuration.options;
in
lib.options.mkOption {
  type = lib.types.submodule {
    freeformType = lib.types.attrsOf (plugin { });
    options = lib.attrsets.mapAttrs (
      id: info:
      lib.options.mkOption {
        type = plugin (schema.${id} or { });
        description = info.description;
        apply = defined declared.${id}.valueMeta.configuration.options;
      }
    ) catalog;
  };
  default = { };
  apply = entries: validateNames (defined declared entries);
  example = {
    call-timer.enable = true;
    message-latency = {
      enable = true;
      threshold = 1.5;
    };
  };
  description = ''
    Sunbird plugins by upstream ID. Set `discord.phoenix.clientMod = "sunbird"`
    and enable Phoenix to use them. Put preferences alongside `enable` using
    Sunbird's original keys. Custom plugins and additional preferences are
    supported. Activation replaces `plugins.json` only when choices are set;
    in-app edits then last until the next activation. To list available plugins
    for your platform, run `nix eval --json github:4evy/nixcord#sunbird.pluginInfo`.
  '';
}
