{
  lib,
  pkgs,
  runtimeFor,
  installDesktop,
  unwrapped,
  runtimeLibrary,
  withSunbird,
  trayPython,
  commandLineArgs,
}:
finalAttrs:
let
  # The FHS root hides the host's /usr, including local spellcheck dictionaries
  hostData = [
    "cursors"
    "fonts"
    "hunspell"
    "icons"
    "myspell"
    "pixmaps"
  ];
in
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
