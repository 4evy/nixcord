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
  stdenv,
  makeShellWrapper,
  gtk3,
  addDriverRunpath,
  makeDesktopItem,
  autoPatchelfHook,
  patchelf,
  cups,
  curl,
  libxdamage,
  libx11,
  libxcb,
  wrapGAppsHook3,
  alsa-lib,
  libgbm,
  nspr,
  nss,
  libpulseaudio,
  systemdLibs,
  at-spi2-core,
  cairo,
  dbus,
  expat,
  ffmpeg_7-headless,
  fontconfig,
  krb5,
  gdk-pixbuf,
  glib,
  libglvnd,
  libnotify,
  libsecret,
  libxcomposite,
  libva,
  libxcursor,
  libxext,
  libxfixes,
  libxrandr,
  libxkbcommon,
  pango,
  pipewire,
  pciutils,
  libdbusmenu,
  wayland,
  speechd-minimal,
  xdg-utils,
}:
finalAttrs: {
  # Only expose libraries loaded dynamically by Electron and native modules
  # Link-time dependencies get a RUNPATH from autoPatchelf instead
  runtimeLibraries = [
    systemdLibs
    libpulseaudio
    fontconfig
    gdk-pixbuf
    gtk3
    libglvnd
    libnotify
    libx11
    libva
    libxcursor
    libxcb
    pipewire
    libdbusmenu
    wayland
    # The staged Krisp module needs libstdc++
    (lib.attrsets.getLib stdenv.cc.cc)
    # Electron dlopens these for keyring storage, GPU discovery and Crashpad
    libsecret
    pciutils
    curl
    # Chromium dlopens GSSAPI for HTTP Negotiate authentication
    krb5.lib
  ]
  ++ lib.lists.optionals withTTS [ speechd-minimal ];

  # Keep NSS out of LD_LIBRARY_PATH so xdg-open cannot leak an incompatible
  # version into Firefox children; autoPatchelf finds it through buildInputs
  libPath = lib.strings.makeLibraryPath finalAttrs.runtimeLibraries;

  nativeBuildInputs = [
    makeShellWrapper
    autoPatchelfHook
    wrapGAppsHook3
  ]
  ++ lib.lists.optionals (moduleSrcs ? discord_ndi) [ patchelf ];

  buildInputs =
    finalAttrs.runtimeLibraries
    ++ [
      alsa-lib
      at-spi2-core
      cairo
      cups
      dbus
      expat
      glib
      libgbm
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxkbcommon
      libxrandr
      nspr
      nss
      pango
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

  preFixup = lib.strings.optionalString (moduleSrcs ? discord_ndi) ''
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
      --prefix LD_LIBRARY_PATH : "$out/${layout.appDir}:${addDriverRunpath.driverLink}/lib" \
      --prefix LD_LIBRARY_PATH : ${finalAttrs.libPath} \
      --suffix VK_ADD_DRIVER_FILES : "${addDriverRunpath.driverLink}/share/vulkan/icd.d" \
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
