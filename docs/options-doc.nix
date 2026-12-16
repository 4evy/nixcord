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

  inherit (import ../modules/lib/plugins/schema.nix { inherit lib; }) settingsPath;
  nixcordPrefix = [
    "programs"
    "nixcord"
  ];
  pluginPrefix = nixcordPrefix ++ [
    "config"
    "plugins"
  ];
  nestedPlugins = [
    "sunbird"
    "moonlight"
  ];
  isPluginOption =
    opt:
    lib.lists.hasPrefix pluginPrefix opt.loc
    && builtins.length opt.loc > builtins.length pluginPrefix + 1;

  # Expand plugin submodules once to retain child declaration positions
  subOptions = option: option.type.getSubOptions option.loc;
  plugins = evaluatedModules.options.programs.nixcord.config.plugins;
  declarations =
    plugins
    // {
      equicordPhoenix = subOptions plugins.equicordPhoenix;
    }
    // lib.attrsets.genAttrs nestedPlugins (
      name: lib.attrsets.mapAttrs (_: subOptions) (subOptions plugins.${name})
    );
  pluginGenerators = {
    moonlight = {
      file = "moonlight.nix";
      category = "moonlight";
    };
    sunbird = {
      file = "sunbird.nix";
      category = "sunbird";
    };
    equicordPhoenix = {
      file = "phoenix.nix";
      category = "equicord-phoenix";
    };
  };

  pluginDeclaration =
    opt:
    let
      pluginPath = lib.lists.removePrefix pluginPrefix opt.loc;
      name = builtins.head pluginPath;
      pluginOptionsFile = "modules/plugins/options/${pluginGenerators.${name}.file or "options.nix"}";
      schemaPath = lib.trivial.pipe (builtins.tail pluginPath) [
        (path: if path != [ ] && lib.lists.last path == "enable" then lib.lists.init path else path)
        settingsPath
        (rest: [ name ] ++ rest)
      ];
      category =
        pluginGenerators.${name}.category
          or (lib.lists.findFirst (key: lib.attrsets.hasAttrByPath schemaPath pluginPaths.${key}) null [
            "equicord"
            "vencord"
            "shared"
          ]);
      # nixosOptionsDoc omits positions from transformOptions; get them from
      # the evaluated option rather than scanning the generated Nix source
      position = lib.trivial.pipe declarations [
        (lib.attrsets.attrByPath pluginPath { })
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
      # The site groups a plugin's enable switch and settings under its ID
      visible =
        opt.visible
        && !(
          lib.lists.hasPrefix pluginPrefix opt.loc
          && builtins.length opt.loc == builtins.length pluginPrefix + 2
          && builtins.elem (builtins.elemAt opt.loc (builtins.length pluginPrefix)) nestedPlugins
        );
      declarations =
        if isPluginOption opt then
          [ (pluginDeclaration opt) ]
        else if lib.lists.hasPrefix nixcordPrefix opt.loc && opt.declarations == [ ] then
          [ (mkGitHubDeclaration "modules/options" null) ]
        else
          map declarationToGitHub opt.declarations;
    };

  evaluatedModules = lib.modules.evalModules {
    modules = [ ../modules/options ];
    class = "homeManager";
    specialArgs = { inherit pkgs; };
  };
in
pkgs.buildPackages.nixosOptionsDoc {
  options = lib.attrsets.removeAttrs evaluatedModules.options [ "_module" ];
  transformOptions = transformOption;
  warningsAreErrors = false;
}
