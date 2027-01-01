{
  brotli,
  fetchurl,
  makeDesktopItem,
  runCommand,
  callPackage,
  pkgs,
  useFHSEnv,
  wrapperArgs,
  runtimeLibrary,
  runtimeFor,
  withSunbird,
  commandLineArgs,
}:
let
  appId = "com.discord.libdiscord";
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
    trayPython
    ;
  passthru = {
    inherit runtimeFor iconArchive;
    trayPython = callPackage ./tray-python.nix { };
    unwrapped =
      if useFHSEnv then
        payload
      else
        callPackage ./native.nix {
          inherit payload;
          runtime = finalAttrs.passthru.runtimeFor pkgs;
        };
    icons =
      runCommand "discord-phoenix-icons"
        {
          nativeBuildInputs = [ brotli ];
          meta = { inherit (finalAttrs.meta) license platforms; };
        }
        ''
          mkdir -p "$out"
          brotli -dc ${finalAttrs.passthru.iconArchive} | tar -xf - --strip-components=1 -C "$out" files/share/icons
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
  launcherArgs = {
    inherit
      installDesktop
      runtimeLibrary
      withSunbird
      trayPython
      unwrapped
      ;
  };
  launcher =
    if useFHSEnv then
      callPackage ./fhs.nix (
        launcherArgs
        // {
          inherit commandLineArgs;
          inherit (finalAttrs.passthru) runtimeFor;
        }
      )
    else
      callPackage ./launcher.nix (
        launcherArgs
        // {
          inherit wrapperArgs;
          runtime = finalAttrs.passthru.runtimeFor pkgs;
        }
      );
in
{ inherit passthru; } // launcher finalAttrs
