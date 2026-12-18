{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.programs.nixcord;
  opts = options.programs.nixcord;
  prefix = [
    "programs"
    "nixcord"
  ];
  path = name: lib.strings.splitString "." name;
  rename = from: to: lib.modules.mkRenamedOptionModule (prefix ++ path from) (prefix ++ path to);
  electronOptions = [
    "installPackage"
    "package"
    "branches"
    "configDir"
    "appDataDir"
    "openASAR.enable"
    "krisp.enable"
    "commandLineArgs"
    "settings"
  ];
  inherit (import ../lib/config/config.nix { inherit lib; }) hasNonDefaultDefinition;
  legacyElectron =
    opts.package.isDefined
    || opts.openASAR.enable.isDefined
    ||
      builtins.any (name: hasNonDefaultDefinition (lib.attrsets.getAttrFromPath (path name) opts.discord))
        (
          electronOptions
          ++ [
            "branch"
            "vencord.enable"
            "equicord.enable"
            "vencord.package"
            "equicord.package"
            "silenceNoModClientWarning"
          ]
        );
  # Keep the old switches typed so two true values cannot silently pick a winner
  migrateMods =
    from: to: first:
    let
      mods = [
        first
        "equicord"
      ];
      old = lib.attrsets.getAttrFromPath (path from) cfg;
      inherit (lib.attrsets.getAttrFromPath (path to) cfg) clientMod;
      declarations = lib.attrsets.getAttrFromPath (path from) opts;
      # Only explicit switches can drive clientMod, never its mirror below
      set = builtins.filter (mod: hasNonDefaultDefinition declarations.${mod}.enable) mods;
      selected = builtins.filter (mod: old.${mod}.enable) set;
      choice = if selected == [ ] then null else builtins.head selected;
    in
    {
      options.programs.nixcord = lib.attrsets.setAttrByPath (path from) (
        lib.attrsets.genAttrs mods (mod: {
          enable = legacyFlag // {
            default = clientMod == mod;
          };
        })
      );
      config = lib.modules.mkIf (cfg.enable && set != [ ]) {
        warnings =
          lib.lists.optional (builtins.length selected <= 1)
            "Replace ${
              lib.strings.concatMapStringsSep " and " (mod: "programs.nixcord.${from}.${mod}.enable") set
            } with programs.nixcord.${to}.clientMod = ${builtins.toJSON choice};";
        assertions = [
          {
            assertion = builtins.length selected <= 1;
            message = "programs.nixcord.${from}.${first}.enable and programs.nixcord.${from}.equicord.enable are mutually exclusive. Choose one ${to}.clientMod.";
          }
        ];
        programs.nixcord = lib.attrsets.setAttrByPath (path to) {
          clientMod = lib.modules.mkIf (choice != null) choice;
        };
      };
    };
  legacyFlag = lib.options.mkOption {
    type = lib.types.bool;
    visible = false;
  };
  implicitElectron = lib.modules.mkOverride 1400 true;
in
{
  imports = map (name: rename "discord.${name}" "discord.electron.${name}") electronOptions ++ [
    (rename "discord.enable" "discord.electron.enable")
    (rename "discord.vencord.package" "vencord.package")
    (rename "discord.equicord.package" "equicord.package")
    (rename "discord.phoenix.sunbird.config.plugins" "config.plugins.sunbird")
    (rename "discord.phoenix.sunbird.config.themes" "discord.phoenix.sunbird.themes")
    (rename "discord.phoenix.equicord.config.plugins" "config.plugins.equicordPhoenix")
    (rename "package" "discord.electron.package")
    (rename "vesktopPackage" "vesktop.package")
    (rename "vesktopConfigDir" "vesktop.configDir")
    (rename "openASAR.enable" "discord.electron.openASAR.enable")
    (lib.modules.mkChangedOptionModule (prefix ++ path "discord.branch") (
      prefix ++ path "discord.electron.branches"
    ) (config: lib.modules.mkDefault [ config.programs.nixcord.discord.branch ]))
    (migrateMods "discord" "discord.electron" "vencord")
    (migrateMods "discord.phoenix" "discord.phoenix" "sunbird")
    (migrateMods "legcord" "legcord" "vencord")
  ];

  options.programs.nixcord.discord.silenceNoModClientWarning = legacyFlag;
  config = lib.modules.mkIf cfg.enable {
    programs.nixcord.discord.electron.enable = lib.modules.mkIf legacyElectron implicitElectron;
    warnings =
      lib.lists.optional
        (legacyElectron && opts.discord.electron.enable.highestPrio == implicitElectron.priority)
        "Legacy Discord settings still enable Electron. Set programs.nixcord.discord.electron.enable = true; to keep it when migrating."
      ++ lib.lists.optional opts.discord.silenceNoModClientWarning.isDefined "Remove programs.nixcord.discord.silenceNoModClientWarning; unmodded clients no longer warn.";
  };
}
