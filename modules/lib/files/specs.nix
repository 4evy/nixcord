{ lib }:
let
  inherit (import ../discord.nix { inherit lib; }) getDiscordBranches getDiscordConfigDir;

  # Home Manager and Hjem link immutable resources and copy writable ones
  mkFile = writable: name: src: dest: {
    inherit
      name
      src
      dest
      writable
      ;
  };
  file = mkFile false;
  writable = mkFile true;

  mkFileSpecs =
    {
      cfg,
      files,
      isQuickCssUsed,
    }:
    let
      inherit (cfg) discord configDir;
      inherit (files) settings quickCss;
      mods = [
        "vencord"
        "equicord"
      ];

      themeFiles =
        name: dir:
        lib.attrsets.mapAttrsToList (
          theme: src: file "${name}-theme-${theme}" src "${dir}/themes/${theme}.css"
        ) files.themes;

      desktopFiles =
        name:
        let
          dir = cfg.${name}.configDir;
          clientSettings = settings."${name}ClientSettingsFile";
          state = settings."${name}StateFile";
        in
        lib.lists.optionals cfg.${name}.enable (
          [
            (file "${name}-settings" settings."${name}SettingsFile" "${dir}/settings/settings.json")
          ]
          ++ lib.lists.optional (clientSettings != null) (
            file "${name}-client-settings" clientSettings "${dir}/settings.json"
          )
          ++ lib.lists.optional (state != null) (file "${name}-state" state "${dir}/state.json")
          ++ lib.lists.optional (isQuickCssUsed cfg."${name}Config") (
            file "${name}-quick-css" quickCss "${dir}/settings/quickCss.css"
          )
          ++ themeFiles name dir
        );

      discordFiles =
        let
          branches = getDiscordBranches cfg;
          branchSettings =
            branch:
            let
              name = if builtins.length branches > 1 then "discord-${branch}-settings" else "discord-settings";
            in
            writable name settings.discordSettingsFile "${getDiscordConfigDir cfg branch}/settings.json";
          modSettings =
            name:
            lib.lists.optional discord.${name}.enable (
              writable "${name}-settings" settings."${name}SettingsFile" "${configDir}/settings/settings.json"
            );
          overrides =
            if discord.equicord.enable then
              cfg.equicordConfig
            else if discord.vencord.enable then
              cfg.vencordConfig
            else
              { };
        in
        lib.lists.optionals discord.enable (
          lib.lists.optional (isQuickCssUsed overrides) (
            file "discord-quick-css" quickCss "${configDir}/settings/quickCss.css"
          )
          ++ lib.lists.optionals (discord.settings != { }) (map branchSettings branches)
          ++ lib.lists.concatMap modSettings mods
          ++ lib.lists.optionals (discord.vencord.enable || discord.equicord.enable) (
            themeFiles "discord" configDir
          )
        );

      phoenixEquicordFiles =
        let
          inherit (discord.phoenix) equicord;
        in
        lib.lists.optional
          (discord.phoenix.enable && equicord.enable && files.phoenixEquicordSettings != null)
          (
            writable "equicord-phoenix-settings" files.phoenixEquicordSettings
              "${equicord.configDir}/settings/settings.json"
          );

      sunbirdFiles =
        let
          inherit (discord.phoenix) sunbird;
          # Sunbird rejects theme symlinks pointing outside its theme directory
          theme =
            name: src:
            let
              extension = if lib.strings.hasSuffix ".json" (toString src) then "json" else "css";
            in
            writable "sunbird-theme-${name}" "${src}" "${sunbird.configDir}/themes/${name}.theme.${extension}";
        in
        lib.lists.optionals (discord.phoenix.enable && sunbird.enable) (
          lib.lists.optional (files.sunbirdSettings != null) (
            writable "sunbird-settings" files.sunbirdSettings "${sunbird.configDir}/plugins.json"
          )
          ++ lib.attrsets.mapAttrsToList theme sunbird.config.themes
        );

      legcordFiles =
        let
          dir = cfg.legcord.configDir;
          bundle =
            mod:
            let
              build = files.legcordWeb.${mod};
              asset = ext: file "legcord-${mod}-${ext}" "${build}/browser.${ext}" "${dir}/${mod}.${ext}";
            in
            lib.lists.optionals (build != null) (
              map asset [
                "js"
                "css"
              ]
            );
        in
        lib.lists.optionals cfg.legcord.enable (
          [ (writable "legcord-settings" files.legcordSettings "${dir}/storage/settings.json") ]
          ++ lib.lists.concatMap bundle mods
        );

      goofcordFiles = lib.lists.optionals (files.goofcordSettings != null) (
        [ (writable "goofcord-settings" files.goofcordSettings "${cfg.goofcord.configDir}/settings.json") ]
        ++ map (asset: file asset.name asset.src asset.dest) files.goofcordAssets
      );
    in
    discordFiles
    ++ phoenixEquicordFiles
    ++ sunbirdFiles
    ++ desktopFiles "vesktop"
    ++ desktopFiles "equibop"
    ++ legcordFiles
    ++ goofcordFiles
    # Dorion writes back to its config during startup
    ++ lib.lists.optional cfg.dorion.enable (
      writable "dorion-config" files.dorionConfig "${cfg.dorion.configDir}/config.json"
    );

  installFile =
    pkgs: spec:
    "${lib.meta.getExe' pkgs.coreutils "install"} -DT --mode=0644 -- ${
      lib.strings.escapeShellArgs [
        spec.src
        spec.dest
      ]
    }";
in
{
  inherit mkFileSpecs installFile;
}
