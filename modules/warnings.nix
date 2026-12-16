# Shared validation: warnings for deprecated/renamed plugins and assertions
# for mutually-exclusive client options.
{
  config,
  lib,
  nixcordContext,
  options,
  pkgs,
  ...
}:
let
  cfg = config.programs.nixcord;

  inherit (import ./lib { inherit lib; })
    isPluginEnabled
    mkAssertions
    branchDirName
    getPrimaryDiscordBranch
    getDiscordConfigDirs
    packageSupportsOverride
    ;
  inherit (nixcordContext) pluginKit;
  inherit (pluginKit)
    pluginNameMigrations
    freeformClientConfigs
    collectDeprecatedPlugins
    ;

  deprecatedTypedPlugins = lib.trivial.pipe pluginNameMigrations [
    (lib.attrsets.filterAttrs (
      oldName: _:
      let
        oldEnableOption = options.programs.nixcord.config.plugins.${oldName}.enable or null;
      in
      isPluginEnabled (cfg.config.plugins.${oldName} or null)
      && lib.options.isOption oldEnableOption
      && oldEnableOption.isDefined
    ))
    lib.attrsets.attrNames
  ];

  deprecatedPluginsSorted = lib.trivial.pipe freeformClientConfigs [
    (lib.lists.concatMap collectDeprecatedPlugins)
    (freeform: deprecatedTypedPlugins ++ freeform)
    (
      names:
      lib.attrsets.genAttrs' names (name: lib.attrsets.nameValuePair (pluginKit.pluginName name) name)
    )
    builtins.attrValues
  ];

  discordConfigDirs = getDiscordConfigDirs cfg;

  generateMigrationWarning =
    oldName:
    let
      newName = pluginNameMigrations.${oldName};
    in
    "'${oldName}' has been renamed to '${newName}'. The old name will continue to work for now but will be removed in a future update. Please update your config to use '${newName}'.";
in
{
  config = lib.modules.mkIf cfg.enable {
    warnings =
      lib.lists.map generateMigrationWarning deprecatedPluginsSorted
      ++ lib.lists.optional cfg.legcord.enable ''
        Legcord is being retired and will stop working when Discord retires
        its current web app. Switch to another client before then.
        Discord Phoenix setup: https://4evy.github.io/nixcord/#sec-phoenix
        Legcord announcement: https://pzurek.dev/blog/the-end-of-legcord/
      ''
      ++
        lib.lists.optional
          (
            cfg.discord.enable
            && !cfg.discord.vencord.enable
            && !cfg.discord.equicord.enable
            && !cfg.discord.silenceNoModClientWarning
          )
          ''
            programs.nixcord.discord.vencord.enable and programs.nixcord.discord.equicord.enable are both disabled. Discord will be installed without Vencord or Equicord.
            To acknowledge and silence this warning, set programs.nixcord.discord.silenceNoModClientWarning to true.
          ''
      ++
        lib.lists.optional
          (
            cfg.discord.enable
            && cfg.discord.krisp.enable
            && !(packageSupportsOverride cfg.discord.package "withKrisp")
          )
          ''
            programs.nixcord.discord.krisp.enable is enabled, but the selected Discord package does not expose the withKrisp patch override. Krisp patching will be skipped for this package.
          '';

    assertions = mkAssertions cfg pluginKit ++ [
      {
        assertion =
          !cfg.discord.enable
          || cfg.discord.appDataDir == null
          || (
            pkgs.stdenvNoCC.hostPlatform.isDarwin && packageSupportsOverride cfg.discord.package "appDataDir"
          );
        message = "programs.nixcord.discord.appDataDir requires Nixcord's Discord package on macOS.";
      }
      {
        assertion =
          !cfg.discord.enable
          || !pkgs.stdenvNoCC.hostPlatform.isDarwin
          || !(packageSupportsOverride cfg.discord.package "appDataDir")
          ||
            builtins.baseNameOf (toString cfg.discord.configDir)
            == branchDirName.${getPrimaryDiscordBranch cfg};
        message = "programs.nixcord.discord.configDir must end with the primary Discord branch's directory name on macOS; set discord.appDataDir to change its parent directory.";
      }
      {
        assertion = !cfg.discord.enable || lib.lists.allUnique discordConfigDirs;
        message = ''
          programs.nixcord.discord.branches resolve multiple branches to the same Discord config directory: ${lib.strings.concatStringsSep ", " discordConfigDirs}. Set programs.nixcord.discord.configDir to a directory for the first branch that does not overlap another branch's standard directory.
        '';
      }
    ];
  };
}
