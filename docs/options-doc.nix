{
  pkgs,
  lib,
  revision ? "main",
}:
let
  nixcordRootPrefix = "${toString ./..}/";

  mkGitHubDeclaration = subpath: line: {
    url =
      "https://github.com/4evy/nixcord/blob/${revision}/${subpath}"
      + lib.strings.optionalString (line != null) "#L${toString line}";
    name = "<nixcord/${subpath}>";
  };

  declarationToGitHub =
    decl:
    let
      declStr = toString decl;
    in
    if lib.strings.hasPrefix nixcordRootPrefix declStr then
      mkGitHubDeclaration (lib.strings.removePrefix nixcordRootPrefix declStr) null
    else
      decl;

  pluginPaths = import ../modules/plugins/schema/schema.nix;
  pluginOptionsFile = "modules/plugins/options/options.nix";

  inherit (import ../modules/lib/plugins/schema.nix { inherit lib; }) settingsPath;
  nixcordPrefix = [
    "programs"
    "nixcord"
  ];
  pluginPrefix = nixcordPrefix ++ [
    "config"
    "plugins"
  ];
  isPluginOption = opt: lib.lists.hasPrefix pluginPrefix opt.loc && opt.loc != pluginPrefix;

  pluginDeclaration =
    opt:
    let
      pluginPath = lib.lists.removePrefix pluginPrefix opt.loc;
      schemaPath = lib.trivial.pipe (builtins.tail pluginPath) [
        (path: if path != [ ] && lib.lists.last path == "enable" then lib.lists.init path else path)
        settingsPath
        (rest: [ (builtins.head pluginPath) ] ++ rest)
      ];
      category =
        lib.lists.findFirst (name: lib.attrsets.hasAttrByPath schemaPath pluginPaths.${name}) null
          [
            "equicord"
            "vencord"
            "shared"
          ];
      # nixosOptionsDoc omits positions from transformOptions; get them from
      # the evaluated option rather than scanning the generated Nix source
      position = lib.trivial.pipe evaluatedModules.options [
        (lib.attrsets.attrByPath opt.loc { })
        (option: option.declarationPositions or [ ])
        (lib.lists.findFirst (pos: toString pos.file == nixcordRootPrefix + pluginOptionsFile) { })
      ];
    in
    mkGitHubDeclaration pluginOptionsFile (position.line or null)
    // lib.attrsets.optionalAttrs (category != null) {
      name = "${category} plugin option";
    };

  transformOption =
    opt:
    opt
    // {
      declarations =
        if isPluginOption opt then
          [ (pluginDeclaration opt) ]
        else if lib.lists.hasPrefix nixcordPrefix opt.loc && opt.declarations == [ ] then
          [ (mkGitHubDeclaration "modules/options" null) ]
        else
          map declarationToGitHub opt.declarations;
    };

  evaluatedModules = lib.modules.evalModules {
    modules = [
      ../modules/options
      {
        # Legacy option shims emit host warnings; documentation only needs their
        # declarations, so sink warnings while checking every other definition
        options.warnings = lib.options.mkSinkUndeclaredOptions { };
      }
    ];
    class = "homeManager";
    specialArgs = { inherit pkgs; };
  };
in
pkgs.buildPackages.nixosOptionsDoc {
  options = lib.attrsets.removeAttrs evaluatedModules.options [ "_module" ];
  transformOptions = transformOption;
  warningsAreErrors = false;
}
