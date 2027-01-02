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
      goofcord,
      patchDorion,
      sunbirdRuntime,
    }:
    let
      inherit (cfg.discord) electron phoenix;
      supports = packageSupportsOverride electron.package;
      withMoonlight = electron.clientMod == "moonlight";
      # Nixpkgs selects the release channel by package name
      branchArgs =
        branch:
        if supports "pname" && !supports "branch" then
          { inherit (byBranch.${branch}) pname; }
        else
          { inherit branch; };
      sharedArgs = {
        withVencord = electron.clientMod == "vencord";
        withEquicord = electron.clientMod == "equicord";
        withOpenASAR = electron.openASAR.enable;
        commandLineArgs =
          if
            electron.package.commandLineArgsAsList or electron.package.passthru.commandLineArgsAsList or false
          then
            electron.commandLineArgs
          else
            lib.strings.escapeShellArgs electron.commandLineArgs;
        vencord = if electron.clientMod == "vencord" then vencord else null;
        equicord = if electron.clientMod == "equicord" then equicord else null;
      }
      # Reset inherited Moonlight overrides without passing a new argument to
      # older packages unless Moonlight is explicitly requested
      // lib.attrsets.optionalAttrs (withMoonlight || supports "withMoonlight") {
        inherit withMoonlight;
      }
      // lib.attrsets.optionalAttrs withMoonlight {
        moonlight = cfg.moonlight.package;
      }
      // lib.attrsets.optionalAttrs (supports "withDispatch") {
        withDispatch = electron.dispatch.enable;
      }
      // lib.attrsets.optionalAttrs (electron.dispatch.openSSL != null && supports "dispatchOpenSSL") {
        dispatchOpenSSL = electron.dispatch.openSSL;
      }
      // lib.attrsets.optionalAttrs (supports "withNdi") {
        withNdi = electron.ndi.enable;
      }
      // lib.attrsets.optionalAttrs (electron.krisp.enable && supports "withKrisp") {
        withKrisp = true;
      }
      // lib.attrsets.optionalAttrs (stdenv.hostPlatform.isDarwin && supports "appDataDir") {
        appDataDir = builtins.dirOf (toString electron.configDir);
      }
      // lib.attrsets.optionalAttrs (stdenv.hostPlatform.isDarwin && supports "modDataDir") {
        modDataDir = toString cfg.configDir;
      };
      discordBranches = lib.attrsets.genAttrs (getDiscordBranches cfg) (
        branch: electron.package.override (sharedArgs // branchArgs branch)
      );
    in
    {
      inherit discordBranches;

      discord = discordBranches.${getPrimaryDiscordBranch cfg};

      phoenix =
        let
          overrides =
            lib.attrsets.optionalAttrs (phoenix.clientMod == "sunbird") { sunbird = sunbirdRuntime; }
            // lib.attrsets.optionalAttrs (phoenix.clientMod == "equicord") {
              equicordPhoenix = phoenix.equicord.package;
            }
            // lib.attrsets.optionalAttrs (phoenix.patch.enable && phoenix.clientMod != "sunbird") {
              withPatches = true;
            }
            // lib.attrsets.optionalAttrs (phoenix.commandLineArgs != [ ]) {
              inherit (phoenix) commandLineArgs;
            };
          unsupported = lib.trivial.pipe overrides [
            builtins.attrNames
            (builtins.filter (arg: !packageSupportsOverride phoenix.package arg))
          ];
        in
        if !phoenix.enable then
          null
        else if overrides == { } then
          phoenix.package
        else if unsupported == [ ] then
          phoenix.package.override overrides
        else
          throw "discord.phoenix.package does not support overrides for: ${lib.strings.concatStringsSep ", " unsupported}";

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

      inherit goofcord;

      dorion =
        if patchDorion then
          cfg.dorion.package.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [ ./dorion.patch ];
            postPatch = (old.postPatch or "") + ''
              cp ${./dorion-merge.js} src-tauri/src/injection/dorion-merge.js
            '';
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
