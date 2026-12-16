{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  cfg = config.programs.nixcord;
  nixcordContext = import ./lib/config/common.nix {
    inherit
      config
      lib
      options
      pkgs
      ;
  };
  inherit (import ./lib/discord.nix { inherit lib; }) branchDirName getPrimaryDiscordBranch;
  basePath =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "${cfg.homeDirectory}/Library/Application Support"
    else
      cfg.xdgConfigHome;
  discordBase = lib.trivial.defaultTo basePath cfg.discord.electron.appDataDir;
in
{
  imports = [
    ./options
    ./options/legacy.nix
    ./plugins/migrations.nix
    ./warnings.nix
  ];

  # Share the same lazy package, file and plugin evaluation with the host
  config._module.args.nixcordContext = nixcordContext;

  config.programs.nixcord = lib.modules.mkIf cfg.enable {
    finalPackage = nixcordContext.packages.final;

    discord.electron.configDir = lib.modules.mkDefault "${discordBase}/${
      branchDirName.${getPrimaryDiscordBranch cfg}
    }";
    configDir =
      if cfg.discord.electron.clientMod == "moonlight" then
        "${basePath}/moonlight-mod"
      else
        lib.modules.mkDefault "${basePath}/${
          if cfg.discord.electron.clientMod == "equicord" then "Equicord" else "Vencord"
        }";
    vesktop.configDir = lib.modules.mkDefault "${basePath}/vesktop";
    equibop.configDir = lib.modules.mkDefault "${basePath}/equibop";
    goofcord.configDir = lib.modules.mkDefault "${basePath}/goofcord/GoofCord";
    dorion.configDir = lib.modules.mkDefault "${basePath}/dorion";
    legcord.configDir = lib.modules.mkDefault "${basePath}/legcord";
  };
}
