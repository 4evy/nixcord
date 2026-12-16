let
  sources = import ./npins;
  nixcord = import sources.nixcord { };
in
{
  imports = [ nixcord.darwinModules.nixcord ];

  nixpkgs.config.allowUnfreePackages = [ "discord" ];

  programs.nixcord = {
    enable = true;
    user = "your-username";
    discord.electron = {
      enable = true;
      clientMod = "vencord";
    };
    config.plugins.hideMedia.enable = true;
  };
}
