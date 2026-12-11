{
  nixpkgs.config.allowUnfreePackages = [ "discord-phoenix" ];

  programs.nixcord = {
    enable = true;
    discord.enable = false;
    discord.phoenix = {
      enable = true;
      # sunbird = {
      #   enable = true;
      #   config.plugins.call-timer.enable = true;
      #   config.plugins.ctrl-enter-send.enable = true;
      #   userPlugins.my-plugin = ./my-plugin.js;
      #   config.plugins.my-plugin.enable = true;
      # };
    };
  };
}
