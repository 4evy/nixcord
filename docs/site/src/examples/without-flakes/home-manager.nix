let
  sources = import ./npins;
  nixcord = import sources.nixcord { };
in
{
  imports = [ nixcord.homeModules.nixcord ];

  # With home-manager.useGlobalPkgs, move this line to the host configuration
  nixpkgs.config.allowUnfreePackages = [ "discord" ];

  programs.nixcord = {
    enable = true;
    discord.electron = {
      enable = true;
      clientMod = "vencord";
    };
    config.plugins.hideMedia.enable = true;
  };
}
