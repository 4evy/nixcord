{
  binaryName,
  desktopName,
  layout,
  moduleSrcs,
  commandLineArgs,
  hasDeployKrisp,
  deployKrisp,
  withTTS ? true,
  enableAutoscroll ? false,
  lib,
  stdenv,
  makeShellWrapper,
  gtk3,
  brotli,
  addDriverRunpath,
  makeDesktopItem,
  autoPatchelfHook,
  patchelf,
  cups,
  curl,
  libdrm,
  libuuid,
  libxdamage,
  libx11,
  libxscrnsaver,
  libxtst,
  libxcb,
  libxshmfence,
  wrapGAppsHook3,
  alsa-lib,
  libgbm,
  nspr,
  nss,
  libpulseaudio,
  libcxx,
  systemdLibs,
  at-spi2-core,
  cairo,
  dbus,
  expat,
  ffmpeg_7-headless,
  fontconfig,
  krb5,
  freetype,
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
  libxi,
  libxrandr,
  libxrender,
  libxkbcommon,
  pango,
  pipewire,
  pciutils,
  libappindicator,
  libdbusmenu,
  wayland,
  speechd-minimal,
  xdg-utils,
}:
finalAttrs:
let
  commandLineArgsString =
    if builtins.isList commandLineArgs then
      lib.strings.escapeShellArgs commandLineArgs
    else
      commandLineArgs;
in
{
  runtimeLibraries = [
    libcxx
    systemdLibs
    libpulseaudio
    libdrm
    libgbm
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libglvnd
    libnotify
    libx11
    libxcomposite
    libuuid
    libva
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxtst
    nspr
    libxcb
    libxkbcommon
    pango
    pipewire
    libxscrnsaver
    libappindicator
    libdbusmenu
    wayland
    (lib.getLib stdenv.cc.cc)
    # Electron dlopens these for keyring storage, GPU discovery and Crashpad
    libsecret
    pciutils
    curl
    # Chromium dlopens GSSAPI for HTTP Negotiate authentication
    krb5.lib
  ]
  ++ lib.optionals withTTS [ speechd-minimal ];

  # Keep NSS out of LD_LIBRARY_PATH so xdg-open cannot leak an incompatible
  # version into Firefox children; autoPatchelf finds it through buildInputs
  libPath = lib.makeLibraryPath finalAttrs.runtimeLibraries;

  nativeBuildInputs = [
    makeShellWrapper
    brotli
    autoPatchelfHook
    wrapGAppsHook3
  ]
  ++ lib.optionals (moduleSrcs ? discord_ndi) [ patchelf ];

  buildInputs = finalAttrs.runtimeLibraries ++ [
    nss
    libxshmfence
  ];

  strictDeps = true;
  dontWrapGApps = true;

  # The legacy discord_dispatch module still links against OpenSSL 1.1
  autoPatchelfIgnoreMissingDeps = [
    "libssl.so.1.1"
    "libcrypto.so.1.1"
  ];

  installPhase = ''
    runHook preInstall

    mkdir --parents "$out/bin" "$out/${layout.appDir}" "$out/share/icons/hicolor/256x256/apps"

    brotli --decompress < $src | tar --extract --file=- --strip-components=1 --directory "$out/${layout.appDir}"
    chmod +x "$out/${layout.executable}"

    ${lib.strings.concatMapAttrsStringSep "\n" (name: src: ''
      mkdir --parents "$out/${layout.modulesDir}/${name}"
      brotli --decompress < ${src} | tar --extract --file=- --strip-components=1 --directory "$out/${layout.modulesDir}/${name}"
    '') moduleSrcs}

    ln --symbolic "$out/${layout.executable}" $out/bin/
    # Keep the lowercase alias and expose the command from Discord's desktop file
    for alias in ${
      lib.escapeShellArgs (
        lib.unique [
          (lib.toLower binaryName)
          finalAttrs.pname
        ]
      )
    }; do
      if [[ ! -e "$out/bin/$alias" ]]; then
        ln --symbolic "$out/${layout.executable}" "$out/bin/$alias"
      fi
    done
    ln --symbolic "$out/${layout.appDir}/discord.png" $out/share/icons/hicolor/256x256/apps/${finalAttrs.pname}.png
    ln --symbolic "$desktopItem/share/applications" $out/share/

    runHook postInstall
  '';

  preFixup = lib.optionalString (moduleSrcs ? discord_ndi) ''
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
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform=wayland --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --add-flags "\''${WAYLAND_DISPLAY:+\''${discordKdeWayland:+--force-device-scale-factor=1}}" \
      ${lib.strings.optionalString withTTS ''
        --run 'if [[ "''${NIXOS_SPEECH:-default}" != "False" ]]; then NIXOS_SPEECH=True; else unset NIXOS_SPEECH; fi' \
        --add-flags "\''${NIXOS_SPEECH:+--enable-speech-dispatcher}" \
      ''} \
      ${lib.strings.optionalString enableAutoscroll "--add-flags \"--enable-blink-features=MiddleClickAutoscroll\""} \
      --prefix XDG_DATA_DIRS : "${gtk3}/share/gsettings-schemas/${gtk3.name}/" \
      --prefix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --prefix LD_LIBRARY_PATH : "$out/${layout.appDir}:${addDriverRunpath.driverLink}/lib" \
      --prefix LD_LIBRARY_PATH : ${finalAttrs.libPath} \
      --suffix VK_ADD_DRIVER_FILES : "${addDriverRunpath.driverLink}/share/vulkan/icd.d" \
      --run "${finalAttrs.stageModules} $out/${layout.modulesDir}" \
      --add-flags ${lib.escapeShellArg commandLineArgsString}
  ''
  + lib.strings.optionalString hasDeployKrisp ''
    # Deploy before staging, outside the launcher's library environment
    wrapProgramShell "$out/${layout.executable}" \
      --run '[ -t 1 ] || exec > /dev/null 2>&1' \
      --run ${lib.strings.escapeShellArg (lib.meta.getExe deployKrisp)}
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
