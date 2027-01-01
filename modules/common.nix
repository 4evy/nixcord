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
  desktopPaths = lib.attrsets.genAttrs' (import ./lib/desktop-clients.nix) (
    client:
    lib.attrsets.nameValuePair client.name {
      configDir = lib.modules.mkDefault "${basePath}/${client.configSubdir or client.name}";
    }
  );
in
{
  imports = [
    ./options
    ./plugins/migrations.nix
    ./warnings.nix
  ];

  # Share the same lazy package, file and plugin evaluation with the host
  config._module.args.nixcordContext = nixcordContext;

  config.programs.nixcord = lib.modules.mkIf cfg.enable (
    desktopPaths
    // {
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
    }
  );
}
