{
  lib,
  brotli,
  fetchurl,
  makeDesktopItem,
  runCommand,
  callPackage,
  pkgs,
  useFHSEnv,
  wrapperArgs,
  runtimeLibrary,
  withSunbird,
  commandLineArgs,
}:
let
  appId = "com.discord.libdiscord";
  runtimeFor = import ./runtime.nix { inherit withSunbird; };
  # The FHS root hides the host's /usr, including local spellcheck dictionaries
  hostData = [
    "cursors"
    "fonts"
    "hunspell"
    "icons"
    "myspell"
    "pixmaps"
  ];

  # Only the tray process needs GTK's Python bindings and GI search paths
  trayPython = pkgs.stdenvNoCC.mkDerivation {
    name = "sunbird-tray-python";
    dontUnpack = true;
    nativeBuildInputs = [
      pkgs.gobject-introspection
      pkgs.wrapGAppsHook3
    ];
    buildInputs = [
      pkgs.gtk3
      pkgs.libayatana-appindicator
    ];
    dontWrapGApps = true;
    installPhase = ''mkdir -p "$out/bin"'';
    # Python -I locates gi relative to argv[0], not a wrapped symlink
    preFixup = ''
      makeWrapper ${(pkgs.python3.withPackages (ps: [ ps.pygobject3 ])).interpreter} \
        "$out/bin/python3" "''${gappsWrapperArgs[@]}"
    '';
  };

  # Pin the official distro that includes icons independently of client updates
  iconArchive = fetchurl {
    name = "discord-phoenix-2.0.2-aarch64-linux.distro";
    url = "https://development.dl2.discordapp.net/distro/phoenix/development/linux/arm64/2.0.2/full.distro";
    hash = "sha256:86d0af33f9defaaae2e30450b5edc7518e26c1c74f3fedf28d051ff59846c403";
  };
in
finalAttrs:
let
  inherit (finalAttrs.passthru)
    desktopItem
    icons
    payload
    unwrapped
    ;
  passthru = {
    unwrapped =
      if useFHSEnv then
        payload
      else
        callPackage ./native.nix {
          inherit payload;
          runtime = runtimeFor pkgs;
        };
    icons =
      runCommand "discord-phoenix-icons"
        {
          nativeBuildInputs = [ brotli ];
          meta = { inherit (finalAttrs.meta) license platforms; };
        }
        ''
          mkdir -p "$out"
          brotli -dc ${iconArchive} | tar -xf - --strip-components=1 -C "$out" files/share/icons
        '';
    desktopItem = makeDesktopItem {
      name = appId;
      desktopName = "Discord Phoenix";
      exec = "${finalAttrs.pname} %u";
      genericName = "Instant Messenger";
      icon = appId;
      mimeTypes = [ "x-scheme-handler/discord" ];
      startupWMClass = appId;
      categories = [
        "Network"
        "InstantMessaging"
      ];
    };
  };
  installDesktop = ''
    mkdir -p "$out/share"
    ln -s ${desktopItem}/share/applications "$out/share/applications"
    ln -s ${unwrapped}/share/doc "$out/share/doc"
    ln -s ${icons}/share/icons "$out/share/icons"
  '';
in
{
  inherit passthru;
}
// (
  if useFHSEnv then
    {
      profile = ''
        # iana-time-zone reads only the first link, not buildFHSEnv's indirection
        if [[ -L /.host-etc/localtime ]]; then
          ln -sfn "$(readlink /.host-etc/localtime)" /etc/localtime
        fi
        export TZDIR=/usr/share/zoneinfo
        # Keep dconf's giomodule.cache separate from glib-networking's
        export GIO_EXTRA_MODULES=${pkgs.dconf.lib}/lib/gio/modules:/usr/lib/gio/modules''${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}
      '';
      # Mount points under the read-only /usr for non-NixOS hosts
      extraBuildCommands = ''
        for dir in ${lib.strings.escapeShellArgs hostData}; do
          mkdir -p "$out/usr/share/$dir"
        done
        touch "$out/usr/lib64/os-release"
      '';
      extraBwrapArgs = [
        "--ro-bind-try /etc/timezone /etc/timezone"
        "--ro-bind-try /usr/lib/os-release /usr/lib64/os-release"
      ]
      ++ map (dir: "--ro-bind-try /usr/share/${dir} /usr/share/${dir}") hostData;
      runScript =
        let
          command = lib.strings.escapeShellArgs ([ (lib.meta.getExe unwrapped) ] ++ commandLineArgs);
        in
        if runtimeLibrary == null then
          command
        else
          pkgs.writeShellScript "discord-phoenix-runtime" ''
            ${lib.strings.optionalString withSunbird ''
              # Keep the restart waiter inside the FHS namespace
              export SUNBIRD="$0"
              export SUNBIRD_DISCORD_VERSION=${lib.strings.escapeShellArg finalAttrs.version}
              export SUNBIRD_TRAY_PYTHON=${trayPython}/bin/python3
            ''}
            export LD_PRELOAD="${runtimeLibrary}''${LD_PRELOAD:+:$LD_PRELOAD}"
            exec ${command} "$@"
          '';
      targetPkgs =
        p:
        let
          runtime = runtimeFor p;
        in
        runtime.linked
        ++ runtime.dlopen
        ++ runtime.gioModules
        ++ runtime.gstPlugins
        ++ runtime.tools
        ++ [
          # CEF uses GSettings for desktop preferences and proxy discovery
          p.gsettings-desktop-schemas
          p.mesa
          p.shared-mime-info
          p.tzdata.out
          p.xkeyboard-config
        ];
      extraInstallCommands = installDesktop;
    }
  else
    callPackage ./launcher.nix {
      inherit
        wrapperArgs
        installDesktop
        runtimeLibrary
        withSunbird
        trayPython
        unwrapped
        ;
      runtime = runtimeFor pkgs;
    } finalAttrs
)
