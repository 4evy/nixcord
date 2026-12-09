{
  nixpkgs.config.allowUnfreePackages = [ "discord-phoenix" ];

  programs.nixcord = {
    enable = true;
    discord.enable = false;
    discord.phoenix = {
      enable = true;
      # sunbird.enable = true;
      # sunbird.plugins.myPlugin = ./my-plugin.js;
    };
  };
}
