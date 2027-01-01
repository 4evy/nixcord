{
  nixpkgs.config.allowUnfreePackages = [
    "discord-phoenix"
    "discord-phoenix-unwrapped"
    "discord-phoenix-payload" # Linux
    "discord-phoenix-icons" # Linux
  ];

  programs.nixcord = {
    enable = true;
    discord.phoenix.enable = true;

    # Optional: add Sunbird and its plugins
    # discord.phoenix.clientMod = "sunbird";
    # config.plugins.sunbird = {
    #   call-timer.enable = true;
    #   message-latency = {
    #     enable = true;
    #     threshold = 1.5;
    #     showBots = true;
    #   };
    # };
  };
}
