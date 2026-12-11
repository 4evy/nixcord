{
  nixpkgs.config.allowUnfreePackages = [
    "discord-phoenix"
    # "insert-dylib" # Uncomment on macOS
  ];

  programs.nixcord = {
    enable = true;
    discord.enable = false;
    discord.phoenix = {
      enable = true;
      sunbird = {
        enable = true;
        config.plugins.call-timer.enable = true;
        config.plugins.ctrl-enter-send.enable = true;
      };
    };
  };
}
