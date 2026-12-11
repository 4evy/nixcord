# In your NixOS or nix-darwin configuration with Hjem already imported
{ inputs, ... }:
{
  hjem.extraModules = [ inputs.nixcord.hjemModules.nixcord ];
  nixpkgs.config.allowUnfreePackages = [ "discord" ];

  hjem.users.your-username.programs.nixcord = {
    enable = true;
    discord.vencord.enable = true;
    config.plugins.hideMedia.enable = true;
  };
}
