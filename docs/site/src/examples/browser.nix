{
  programs.nixcord = {
    enable = true;

    browser = {
      enable = true;
      client = "vencord"; # Or "equicord"
    };

    config.plugins.hideMedia.enable = true;
  };
}
