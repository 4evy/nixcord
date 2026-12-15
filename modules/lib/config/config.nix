{ lib, ... }:
let
  hasNonDefaultDefinition = option: option.highestPrio < (lib.modules.mkOptionDefault null).priority;

  # Read only defined option values so absent upstream settings stay absent
  configFromOptions =
    include: opts:
    lib.trivial.pipe opts [
      builtins.attrNames
      (lib.lists.concatMap (
        name:
        let
          option = opts.${name};
        in
        if lib.options.isOption option then
          lib.lists.optional (option.isDefined && include option) (
            lib.attrsets.nameValuePair name option.value
          )
        else
          let
            children = configFromOptions include option;
          in
          lib.lists.optional (children != { }) (lib.attrsets.nameValuePair name children)
      ))
      builtins.listToAttrs
    ];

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
    hasNonDefaultDefinition
    mkIsQuickCssUsed
    toSnakeCase
    mkDorionConfigAttrs
    ;
}
