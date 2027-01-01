{
  programs.nixcord = {
    enable = true;
    vesktop = {
      enable = true;
      settings = {
        tray = true;
        minimizeToTray = true;
      };
    };
    config.plugins.hideMedia.enable = true;
  };
}
