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
    if lib.hasPrefix nixcordRootPrefix declStr then
      mkGitHubDeclaration (lib.strings.removePrefix nixcordRootPrefix declStr) null
    else
      decl;

  pluginPaths = import ../modules/plugins/schema/schema.nix;
  pluginOptionsFile = "modules/plugins/options/options.nix";

  isNixcordOption = opt: lib.lists.hasPrefix [ "programs" "nixcord" ] opt.loc;

  isPluginOption =
    opt:
    lib.lists.hasPrefix [
      "programs"
      "nixcord"
      "config"
      "plugins"
    ] opt.loc
    && lib.lists.length opt.loc >= 5;

  pluginDeclaration =
    opt:
    let
      pluginName = lib.lists.elemAt opt.loc 4;
      settingPath = lib.lists.drop 5 opt.loc;
      sourceSettingPath =
        if settingPath != [ ] && lib.lists.last settingPath == "enable" then
          lib.lists.init settingPath
        else
          settingPath;
      schemaPath = lib.lists.concatMap (name: [
        "settings"
        name
      ]) sourceSettingPath;
      category =
        lib.findFirst
          (
            category:
            lib.hasAttrByPath (
              [
                category
                pluginName
              ]
              ++ schemaPath
            ) pluginPaths
          )
          null
          [
            "equicord"
            "vencord"
            "shared"
          ];
      # nixosOptionsDoc omits positions from transformOptions; get them from
      # the evaluated option rather than scanning the generated Nix source
      option = lib.attrByPath opt.loc { } evaluatedModules.options;
      position = lib.findFirst (pos: toString pos.file == nixcordRootPrefix + pluginOptionsFile) { } (
        option.declarationPositions or [ ]
      );
    in
    mkGitHubDeclaration pluginOptionsFile (position.line or null)
    // lib.optionalAttrs (category != null) {
      name = "${category} plugin option";
    };

  transformOption =
    opt:
    opt
    // {
      declarations =
        if isPluginOption opt then
          [ (pluginDeclaration opt) ]
        else if isNixcordOption opt && opt.declarations == [ ] then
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
