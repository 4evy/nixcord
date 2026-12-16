{
  programs.nixcord = {
    enable = true;

    discord.electron = {
      enable = true;
      clientMod = "vencord"; # Or "equicord"
    };

    # Omit the Electron block to use Vesktop alone
    vesktop.enable = true;

    quickCss = "body { --font-primary: monospace; }";
    config = {
      useQuickCss = true;
      plugins = {
        hideMedia.enable = true;
        ignoreActivities = {
          enable = true;
          ignorePlaying = true;
        };
      };
    };
  };
}
