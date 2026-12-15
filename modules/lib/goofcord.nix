{
  lib,
  pkgs,
  cfg,
  themes,
  quickCss,
  fullConfig,
  browserBuild,
}:
let
  inherit (cfg) goofcord;
  enabled = goofcord.enable && goofcord.package != null;
  settingsKey = if goofcord.clientMod == "vencord" then "VencordSettings" else "EquicordSettings";
  goofcordModSettings = builtins.toJSON fullConfig;
  goofcordSettingsBootstrapText = ''
    ;localStorage.setItem(${builtins.toJSON settingsKey}, ${builtins.toJSON goofcordModSettings});
  '';
  bootstrap = pkgs.writeText "goofcord-settings-bootstrap.js" goofcordSettingsBootstrapText;

  enabledThemes = lib.lists.concatMap (
    filename:
    let
      name = lib.strings.removeSuffix ".css" filename;
    in
    lib.lists.optional (themes ? ${name}) themes.${name}
  ) (fullConfig.enabledThemes or [ ]);
  goofcordThemes =
    if enabledThemes == [ ] then
      pkgs.writeText "goofcord-themes.css" ""
    else
      pkgs.concatText "goofcord-themes.css" (
        lib.strings.intersperse (pkgs.writeText "goofcord-theme-separator" "\n") enabledThemes
      );

  unwrapped = goofcord.package;
  installAssets = renderer: ''
    dir="$out/share/goofcord"
    mkdir -p "$dir"
    cat ${renderer}/preVencord.js ${bootstrap} > "$dir/preVencord.js"
    cp ${renderer}/postVencord.js "$dir/postVencord.js"
    cp ${browserBuild}/browser.js "$dir/clientMod.js"
    cp ${browserBuild}/browser.css "$dir/clientMod.css"
    cp ${quickCss} "$dir/quickCss.css"
    cp ${goofcordThemes} "$dir/themes.css"
  '';
  package =
    if !enabled then
      unwrapped
    else if unwrapped ? rendererAssets then
      pkgs.buildEnv {
        inherit (unwrapped) name meta;
        paths = [
          unwrapped
          (pkgs.runCommandLocal "goofcord-assets" { } (installAssets unwrapped.rendererAssets))
        ];
        passthru = { inherit unwrapped; };
      }
    else
      # Custom builds may only expose the generated scripts at install time
      unwrapped.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + installAssets "assets";
      });
  goofcordSupport = if enabled then "${package}/share/goofcord" else null;

  # The downloader derives local filenames from the setting key and extension
  asset = name: key: file: {
    inherit key;
    name = "goofcord-${name}";
    src = "${goofcordSupport}/${file}";
    target = "${key}.${lib.lists.last (lib.strings.splitString "." file)}";
  };
  assets = lib.lists.optionals enabled [
    (asset "pre-vencord" "PreVencord" "preVencord.js")
    (asset "post-vencord" "PostVencord" "postVencord.js")
    (asset "client-mod-js" "ClientMod" "clientMod.js")
    (asset "client-mod-css" "ClientModStyles" "clientMod.css")
    (asset "quick-css" "QuickCSS" "quickCss.css")
    (asset "themes" "Themes" "themes.css")
  ];
  targets = map (item: item.target) assets;
  settingsAssets = goofcord.settings.assets or { };
  goofcordAttrs =
    goofcord.settings
    // lib.attrsets.optionalAttrs goofcord.autoscroll.enable { autoscroll = true; }
    // {
      assets =
        lib.attrsets.optionalAttrs (builtins.isAttrs settingsAssets) settingsAssets
        // goofcord.extraAssets
        // lib.attrsets.genAttrs' assets (item: lib.attrsets.nameValuePair item.key item.src);
      # Let GoofCord remove obsolete copies before loading the new assets
      managedFiles =
        targets
        ++ map (name: "Nixcord${name}") targets
        ++ [
          "Vencord.js"
          "VencordStyles.css"
          "Equicord.js"
          "EquicordStyles.css"
        ];
    };
in
{
  inherit package;
  configs = { inherit goofcordAttrs goofcordModSettings goofcordSettingsBootstrapText; };
  files = {
    inherit goofcordSupport goofcordThemes;
    goofcordQuickCss = quickCss;
    goofcordSettings =
      if enabled then (pkgs.formats.json { }).generate "goofcord-settings.json" goofcordAttrs else null;
    goofcordAssets = map (item: {
      inherit (item) name src;
      dest = "${goofcord.configDir}/assets/${item.target}";
    }) assets;
  };
}
