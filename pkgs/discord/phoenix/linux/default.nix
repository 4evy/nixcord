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
  sunbird,
  commandLineArgs,
}:
let
  appId = "com.discord.libdiscord";
  runtimeFor = import ./runtime.nix;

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
        export GIO_EXTRA_MODULES=/usr/lib/gio/modules''${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}
      '';
      # Mount points under the read-only /usr for non-NixOS hosts
      extraBuildCommands = ''
        mkdir -p "$out/usr/share/fonts"
        touch "$out/usr/lib64/os-release"
      '';
      extraBwrapArgs = [
        "--ro-bind-try /etc/timezone /etc/timezone"
        "--ro-bind-try /usr/share/fonts /usr/share/fonts"
        "--ro-bind-try /usr/lib/os-release /usr/lib64/os-release"
      ];
      runScript =
        lib.optionalString (
          sunbird != null
        ) ''env LD_PRELOAD="${sunbird}/lib/libphoenix.so''${LD_PRELOAD:+:$LD_PRELOAD}" ''
        + lib.escapeShellArgs ([ (lib.getExe unwrapped) ] ++ commandLineArgs);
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
          p.mesa
          p.tzdata.out
        ];
      extraInstallCommands = installDesktop;
    }
  else
    callPackage ./launcher.nix {
      inherit
        wrapperArgs
        installDesktop
        sunbird
        unwrapped
        ;
      runtime = runtimeFor pkgs;
    } finalAttrs
)
