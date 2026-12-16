let
  sources = import ./npins;
  nixcord = import sources.nixcord { };
in
{
  hjem.extraModules = [ nixcord.hjemModules.nixcord ];
  nixpkgs.config.allowUnfreePackages = [ "discord" ];

  hjem.users.your-username.programs.nixcord = {
    enable = true;
    discord.electron = {
      enable = true;
      clientMod = "vencord";
    };
    config.plugins.hideMedia.enable = true;
  };
}
