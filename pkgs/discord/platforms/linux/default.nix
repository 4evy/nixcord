{
  binaryName,
  desktopName,
  layout,
  moduleSrcs,
  commandLineArgs,
  dispatchOpenSSL,
  withTTS ? true,
  enableAutoscroll ? false,
  lib,
  pkgs,
  makeShellWrapper,
  gtk3,
  addDriverRunpath,
  makeDesktopItem,
  autoPatchelfHook,
  patchelf,
  wrapGAppsHook3,
  ffmpeg_7-headless,
  glib,
  libnotify,
  libsecret,
  libdbusmenu,
  speechd-minimal,
  systemdLibs,
  xdg-utils,
}:
let
  runtime = import ../../linux-runtime.nix pkgs;
  dlopen =
    runtime.dlopen
    ++ [
      libdbusmenu
      libnotify
      libsecret
      systemdLibs # discord_utils opens libsystemd independently of libudev
    ]
    ++ lib.lists.optional withTTS speechd-minimal;
in
finalAttrs: {
  # Staged modules and ANGLE load libraries themselves. Use per-object
  # RUNPATHs so xdg-open and its children don't inherit Discord's libraries
  appendRunpaths = [
    "${placeholder "out"}/${layout.appDir}"
  ]
  ++ map (pkg: "${lib.attrsets.getLib pkg}/lib") dlopen
  ++ [
    "${addDriverRunpath.driverLink}/lib"
  ];

  nativeBuildInputs = [
    makeShellWrapper
    autoPatchelfHook
    wrapGAppsHook3
    patchelf
  ];

  buildInputs =
    runtime.linked
    ++ dlopen
    ++ [
      glib
      gtk3
    ]
    ++ lib.lists.optional (moduleSrcs ? discord_dispatch) dispatchOpenSSL;

  strictDeps = true;
  dontWrapGApps = true;

  postInstall = ''
    chmod +x "$out/${layout.executable}"
    # Keep the lowercase alias and expose the command from Discord's desktop file
    for alias in ${
      lib.trivial.pipe
        [
          (lib.strings.toLower binaryName)
          finalAttrs.pname
        ]
        [
          lib.lists.unique
          lib.strings.escapeShellArgs
        ]
    }; do
      if [[ ! -e "$out/bin/$alias" ]]; then
        ln --symbolic "$out/${layout.executable}" "$out/bin/$alias"
      fi
    done

    mkdir --parents "$out/share/icons/hicolor/256x256/apps"
    ln --symbolic "$out/${layout.appDir}/discord.png" $out/share/icons/hicolor/256x256/apps/${finalAttrs.pname}.png
    ln --symbolic "$desktopItem/share/applications" $out/share/
  '';

  preFixup = ''
    # The downloaded OpenH264 codec has no Nix RUNPATH. Load its C++ runtime
    # with the bundled FFmpeg before it dlopens the codec in Chromium processes
    patchelf --add-needed libstdc++.so.6 "$out/${layout.appDir}/libffmpeg.so"
  ''
  + lib.strings.optionalString (moduleSrcs ? discord_ndi) ''
    addNdiCodecRunpath() {
      # NDI dlopens the FFmpeg 7 ABI; keep it out of other processes' search paths
      patchelf --add-rpath "${ffmpeg_7-headless.lib}/lib" \
        "$out/${layout.modulesDir}/discord_ndi/libndi.so.6"
    }
    # autoPatchelf rewrites RUNPATH from link-time dependencies
    postFixupHooks+=(addNdiCodecRunpath)
  '';

  # GApps prepares its wrapper arguments in preFixupPhases
  postFixup = ''
    # Redirect before staging so the helper inherits usable output streams
    wrapProgramShell "$out/${layout.executable}" \
      --run '[ -t 1 ] || exec > /dev/null 2>&1' \
      --set DISCORD_LAUNCHER_PATH "$out/${layout.executable}" \
      "''${gappsWrapperArgs[@]}" \
      --prefix XDG_DATA_DIRS : "${gtk3}/share/gsettings-schemas/${gtk3.name}/" \
      --prefix PATH : ${lib.strings.makeBinPath [ xdg-utils ]} \
      --run ${lib.strings.escapeShellArg runtime.driverEnv} \
      --run ${lib.strings.escapeShellArg ''
        # Electron forwards all wrapper and user arguments on relaunch
        if [[ ''${NIXCORD_RELAUNCH:-} != 1 ]]; then
          nixcordFlags=()
          if [[ -n ''${WAYLAND_DISPLAY:-} ]]; then
            if [[ -n ''${NIXOS_OZONE_WL:-} ]]; then
              nixcordFlags+=(--ozone-platform=wayland --enable-wayland-ime=true)
            fi
            if [[ :''${XDG_CURRENT_DESKTOP:-}: == *:KDE:* ]]; then
              nixcordFlags+=(--force-device-scale-factor=1)
            fi
          fi
          ${lib.strings.optionalString withTTS ''
            if [[ ''${NIXOS_SPEECH:-default} != False ]]; then
              nixcordFlags+=(--enable-speech-dispatcher)
            fi
          ''}
          ${lib.strings.optionalString enableAutoscroll "nixcordFlags+=(--enable-blink-features=MiddleClickAutoscroll)"}
          set -- "''${nixcordFlags[@]}" ${
            if builtins.isList commandLineArgs then
              lib.strings.escapeShellArgs commandLineArgs
            else
              commandLineArgs
          } "$@"
        fi
      ''} \
      --unset NIXCORD_RELAUNCH \
      --run "${finalAttrs.stageModules} $out/${layout.modulesDir}"
  '';

  desktopItem = makeDesktopItem {
    name = finalAttrs.pname;
    exec = "${finalAttrs.pname} --url -- %u";
    icon = finalAttrs.pname;
    inherit desktopName;
    comment = finalAttrs.meta.description;
    genericName = "Instant Messenger";
    categories = [
      "Network"
      "InstantMessaging"
    ];
    mimeTypes = [ "x-scheme-handler/discord" ];
    startupWMClass = finalAttrs.pname;
  };
}
