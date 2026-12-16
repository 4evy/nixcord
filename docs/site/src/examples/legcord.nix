{
  programs.nixcord = {
    enable = true;
    legcord = {
      enable = true;
      clientMod = "vencord"; # Or "equicord"

      settings = {
        channel = "stable";
        tray = "dynamic";
        minimizeToTray = true;
        doneSetup = true;
      };
    };
  };
}
