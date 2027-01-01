{
  nixpkgs.config.allowUnfreePackages = [
    "discord-phoenix"
    "discord-phoenix-unwrapped"
    "discord-phoenix-payload" # Linux
    "discord-phoenix-icons" # Linux
    # "insert-dylib" # Uncomment on macOS
  ];

  programs.nixcord = {
    enable = true;
    discord.phoenix = {
      enable = true;
      clientMod = "sunbird";
    };
    config.plugins.sunbird = {
      call-timer.enable = true;
      ctrl-enter-send.enable = true;
    };
  };
}
