# darwin-configuration.nix
{ inputs, ... }:
{
  imports = [ inputs.nixcord.darwinModules.nixcord ];

  nixpkgs.config.allowUnfreePackages = [ "discord" ];

  programs.nixcord = {
    enable = true;
    user = "your-username";
    discord.vencord.enable = true;
    config.plugins.hideMedia.enable = true;
  };
}
