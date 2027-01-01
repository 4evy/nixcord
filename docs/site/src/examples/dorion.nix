{
  programs.nixcord = {
    enable = true;
    dorion = {
      enable = true;
      zoom = "1.25";
      useNativeTitlebar = true;
    };
    config.plugins.hideMedia.enable = true;
  };
}
