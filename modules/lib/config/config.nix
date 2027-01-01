{ lib, ... }:
let
  hasNonDefaultDefinition = option: option.highestPrio < (lib.modules.mkOptionDefault null).priority;

  # Unset declarations have no readable value. Freeform keys have no
  # declaration, but are already limited to the user's definitions
  definedSubmoduleAttrs =
    option:
    let
      declared = option.valueMeta.configuration.options;
    in
    lib.attrsets.filterAttrs (name: _: declared.${name}.isDefined or true);

  # Read only defined option values so absent upstream settings stay absent
  configFromOptions =
    include: opts:
    lib.attrsets.concatMapAttrs (
      name: option:
      if lib.options.isOption option then
        lib.attrsets.optionalAttrs (option.isDefined && include option) { ${name} = option.value; }
      else
        let
          children = configFromOptions include option;
        in
        lib.attrsets.optionalAttrs (children != { }) { ${name} = children; }
    ) opts;

  mkIsQuickCssUsed =
    cfg: appConfig:
    cfg.quickCss != ""
    && (appConfig.useQuickCss or cfg.extraConfig.useQuickCss or cfg.config.useQuickCss) == true;

  inherit (import ../normalization/casing.nix { inherit lib; }) toSnakeCase;

  mkDorionConfigAttrs =
    cfg:
    lib.trivial.pipe cfg.dorion [
      (
        attrs:
        lib.attrsets.removeAttrs attrs [
          "enable"
          "installPackage"
          "package"
          "configDir"
          "extraSettings"
        ]
      )
      (lib.attrsets.mapAttrs' (name: value: lib.attrsets.nameValuePair (toSnakeCase name) value))
      (attrs: { autoupdate = false; } // attrs)
      (attrs: attrs // cfg.dorion.extraSettings)
    ];
in
{
  inherit
    configFromOptions
    definedSubmoduleAttrs
    hasNonDefaultDefinition
    mkIsQuickCssUsed
    toSnakeCase
    mkDorionConfigAttrs
    ;
}
