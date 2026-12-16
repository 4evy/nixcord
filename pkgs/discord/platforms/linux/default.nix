{
  binaryName,
  desktopName,
  layout,
  moduleSrcs,
  commandLineArgs,
  deployKrisp,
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
    # The separately deployed Krisp module needs libstdc++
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

  buildInputs = finalAttrs.runtimeLibraries ++ [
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
  ];

  strictDeps = true;
  dontWrapGApps = true;

  # The legacy discord_dispatch module still links against OpenSSL 1.1
  autoPatchelfIgnoreMissingDeps = [
    "libssl.so.1.1"
    "libcrypto.so.1.1"
  ];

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
    # Helpers inherit stdio too, so redirect before staging or deployment
    wrapProgramShell "$out/${layout.executable}" \
      --run '[ -t 1 ] || exec > /dev/null 2>&1' \
      "''${gappsWrapperArgs[@]}" \
      --run 'case ":''${XDG_CURRENT_DESKTOP:-}:" in *:KDE:*) discordKdeWayland=1 ;; *) unset discordKdeWayland ;; esac' \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform=wayland --enable-wayland-ime=true}}" \
      --add-flags "\''${WAYLAND_DISPLAY:+\''${discordKdeWayland:+--force-device-scale-factor=1}}" \
      ${lib.strings.optionalString withTTS ''
        --run 'if [[ "''${NIXOS_SPEECH:-default}" != "False" ]]; then NIXOS_SPEECH=True; else unset NIXOS_SPEECH; fi' \
        --add-flags "\''${NIXOS_SPEECH:+--enable-speech-dispatcher}" \
      ''} \
      ${lib.strings.optionalString enableAutoscroll "--add-flags \"--enable-blink-features=MiddleClickAutoscroll\""} \
      --prefix XDG_DATA_DIRS : "${gtk3}/share/gsettings-schemas/${gtk3.name}/" \
      --prefix PATH : ${lib.strings.makeBinPath [ xdg-utils ]} \
      --prefix LD_LIBRARY_PATH : "$out/${layout.appDir}:${addDriverRunpath.driverLink}/lib" \
      --prefix LD_LIBRARY_PATH : ${finalAttrs.libPath} \
      --suffix VK_ADD_DRIVER_FILES : "${addDriverRunpath.driverLink}/share/vulkan/icd.d" \
      --run "${finalAttrs.stageModules} $out/${layout.modulesDir}" \
      --add-flags ${
        lib.strings.escapeShellArg (
          if builtins.isList commandLineArgs then
            lib.strings.escapeShellArgs commandLineArgs
          else
            commandLineArgs
        )
      }
  ''
  + lib.strings.optionalString (deployKrisp != null) ''
    # Deploy before staging, outside the launcher's library environment
    wrapProgramShell "$out/${layout.executable}" \
      --run '[ -t 1 ] || exec > /dev/null 2>&1' \
      --run ${lib.strings.escapeShellArg deployKrisp}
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
