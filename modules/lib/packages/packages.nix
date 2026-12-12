{
  lib,
  libva,
  stdenv,
}:
let
  inherit (import ../discord.nix { inherit lib; })
    byBranch
    getDiscordBranches
    getPrimaryDiscordBranch
    packageSupportsOverride
    ;

  # Apply the selected mods and package options to each client
  mkFinalPackages =
    {
      cfg,
      vencord,
      equicord,
      goofcordBrowserBuild,
      goofcordSettingsBootstrap,
      goofcordQuickCss,
      goofcordThemes,
      patchDorion,
      sunbirdRuntime,
    }:
    let
      inherit (cfg) discord;
      supports = packageSupportsOverride discord.package;
      # Nixpkgs selects the release channel by package name
      branchArgs =
        branch:
        if supports "pname" && !supports "branch" then
          { inherit (byBranch.${branch}) pname; }
        else
          { inherit branch; };
      sharedArgs = {
        withVencord = discord.vencord.enable;
        withEquicord = discord.equicord.enable;
        withOpenASAR = discord.openASAR.enable;
        commandLineArgs =
          if discord.package.passthru.commandLineArgsAsList or false then
            discord.commandLineArgs
          else
            lib.escapeShellArgs discord.commandLineArgs;
        vencord = if discord.vencord.enable then vencord else null;
        equicord = if discord.equicord.enable then equicord else null;
      }
      // lib.optionalAttrs (discord.krisp.enable && supports "withKrisp") {
        withKrisp = true;
      }
      // lib.optionalAttrs (stdenv.hostPlatform.isDarwin && supports "appDataDir") {
        appDataDir = builtins.dirOf (toString discord.configDir);
      }
      // lib.optionalAttrs (stdenv.hostPlatform.isDarwin && supports "modDataDir") {
        modDataDir = toString cfg.configDir;
      };
      discordBranches = lib.genAttrs (getDiscordBranches cfg) (
        branch: discord.package.override (sharedArgs // branchArgs branch)
      );
    in
    {
      inherit discordBranches;

      discord = discordBranches.${getPrimaryDiscordBranch cfg};

      phoenix =
        let
          inherit (discord) phoenix;
          overrides =
            lib.optionalAttrs phoenix.sunbird.enable { sunbird = sunbirdRuntime; }
            // lib.optionalAttrs (phoenix.patch.enable && !phoenix.sunbird.enable) { withPatches = true; }
            // lib.optionalAttrs (phoenix.commandLineArgs != [ ]) {
              inherit (phoenix) commandLineArgs;
            };
          unsupported = builtins.filter (arg: !packageSupportsOverride phoenix.package arg) (
            builtins.attrNames overrides
          );
        in
        if !phoenix.enable then
          null
        else if overrides == { } then
          phoenix.package
        else if unsupported == [ ] then
          phoenix.package.override overrides
        else
          throw "discord.phoenix.package does not support overrides for: ${lib.concatStringsSep ", " unsupported}";

      vesktop = cfg.vesktop.package.override {
        withSystemVencord = cfg.vesktop.useSystemVencord;
        withMiddleClickScroll = cfg.vesktop.autoscroll.enable;
        inherit vencord;
      };

      equibop =
        if cfg.equibop.package != null then
          (cfg.equibop.package.override {
            withMiddleClickScroll = cfg.equibop.autoscroll.enable;
          }).overrideAttrs
            (old: {
              postPatch =
                (old.postPatch or "")
                + lib.strings.optionalString cfg.equibop.useSystemEquicord ''
                  equicordPatchTarget=
                  for file in src/main/vencordDir.ts src/main/constants.ts; do
                    if [ -f "$file" ] && grep --fixed-strings --quiet 'join(SESSION_DATA_DIR, "equicord.asar")' "$file"; then
                      equicordPatchTarget="$file"
                      break
                    fi
                  done

                  if [ -z "$equicordPatchTarget" ]; then
                    echo "could not find Equibop Equicord asar path to patch" >&2
                    exit 1
                  fi

                  substituteInPlace "$equicordPatchTarget" \
                    --replace-fail \
                      'join(SESSION_DATA_DIR, "equicord.asar")' \
                      '"${equicord}/equibop.asar"'
                '';
              postFixup = (old.postFixup or "") + ''
                wrapProgram $out/bin/equibop \
                  --prefix LD_LIBRARY_PATH : "${
                    lib.strings.makeLibraryPath [
                      libva
                      stdenv.cc.cc.lib
                    ]
                  }"
              '';
            })
        else
          null;

      goofcord =
        if cfg.goofcord.package == null || !cfg.goofcord.enable then
          cfg.goofcord.package
        else
          cfg.goofcord.package.overrideAttrs (old: {
            postInstall = (old.postInstall or "") + ''
              supportDir="$out/share/goofcord"
              mkdir --parents "$supportDir"

              cat assets/preVencord.js ${lib.strings.escapeShellArg goofcordSettingsBootstrap} \
                > "$supportDir/preVencord.js"
              cp assets/postVencord.js "$supportDir/postVencord.js"
              cp ${lib.strings.escapeShellArg "${goofcordBrowserBuild}/browser.js"} \
                "$supportDir/clientMod.js"
              cp ${lib.strings.escapeShellArg "${goofcordBrowserBuild}/browser.css"} \
                "$supportDir/clientMod.css"
              cp ${lib.strings.escapeShellArg goofcordQuickCss} "$supportDir/quickCss.css"
              cp ${lib.strings.escapeShellArg goofcordThemes} "$supportDir/themes.css"
            '';
          });

      dorion =
        if patchDorion then
          cfg.dorion.package.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [ ./dorion.patch ];
          })
        else
          cfg.dorion.package;

      legcord = cfg.legcord.package;
    };

in
{
  inherit mkFinalPackages;
  inherit (import ./installed.nix { inherit lib; }) mkInstalledPackages;
}
