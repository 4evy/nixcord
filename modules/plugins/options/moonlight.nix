{
  lib,
  options,
  jsonType,
}:
let
  catalog = lib.trivial.importJSON ../../../pkgs/moonlight/catalog.json;
  declared = options.programs.nixcord.config.plugins.moonlight.valueMeta.configuration.options;
  defined = declarations: lib.attrsets.filterAttrs (name: _: declarations.${name}.isDefined);

  setting =
    key: spec:
    let
      choices = lib.types.enum (map (choice: choice.value or choice) spec.options);
      types = {
        boolean = lib.types.bool;
        number =
          if spec ? min && spec ? max then lib.types.numbers.between spec.min spec.max else lib.types.number;
        string = lib.types.str;
        multilinestring = lib.types.lines;
        select = choices;
        multiselect = lib.types.listOf choices;
        list = lib.types.listOf lib.types.str;
        dictionary = lib.types.attrsOf lib.types.str;
        custom = jsonType;
      };
    in
    lib.options.mkOption {
      type = types.${spec.type};
      description =
        (spec.description or spec.displayName or key)
        + lib.strings.optionalString (
          spec ? default
        ) " (upstream default: `${builtins.toJSON spec.default}`)";
    };

  plugin =
    id: info:
    lib.options.mkOption {
      type = lib.types.submodule {
        options = lib.attrsets.mapAttrs setting info.settings // {
          enable = lib.options.mkOption {
            type = lib.types.bool;
            description =
              "Whether to enable ${info.name}. ${info.description}"
              + lib.strings.optionalString (
                info.apiLevel != catalog.apiLevel
              ) " Unavailable: this release does not target Moonlight API ${toString catalog.apiLevel}.";
          };
        };
      };
      description = info.description;
      apply = defined declared.${id}.valueMeta.configuration.options;
    };
in
lib.options.mkOption {
  type = lib.types.submodule { options = lib.attrsets.mapAttrs plugin catalog.plugins; };
  default = { };
  apply = defined declared;
  example.betterFolders = {
    enable = true;
    showFolderIcon = "never";
  };
  description = ''
    Moonlight core and official repository extensions by upstream ID. Enable
    Discord Electron with `clientMod = "moonlight"` to use them. Enabled
    extensions and their dependencies are provided by Nix. Omit `enable` to
    keep the upstream default. Only explicitly set preferences are written.
  '';
}
