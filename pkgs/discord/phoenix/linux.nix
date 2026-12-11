{
  lib,
  stdenvNoCC,
  brotli,
  bun,
  expiryPatcher,
  fetchurl,
  makeDesktopItem,
  runCommand,
  callPackage,
  pkgs,
  useFHSEnv,
  patchStandalone,
  patcher,
  sunbird,
  commandLineArgs,
}:
let
  appId = "com.discord.libdiscord";
  inherit (stdenvNoCC.hostPlatform) isx86_64;
  host = "discord-phoenix";
  hostAbi = if isx86_64 then "x86_64" else "arm64-v8a";
  runtimeFor = import ./linux-runtime.nix;
  payloadInputs = [
    brotli
  ]
  ++ lib.optionals patchStandalone [
    bun
    expiryPatcher
  ];

  # Pin the official distro that includes icons independently of client updates
  iconArchive = fetchurl {
    name = "discord-phoenix-2.0.2-aarch64-linux.distro";
    url = "https://development.dl2.discordapp.net/distro/phoenix/development/linux/arm64/2.0.2/full.distro";
    hash = "sha256:86d0af33f9defaaae2e30450b5edc7518e26c1c74f3fedf28d051ff59846c403";
  };
  icons = runCommand "discord-phoenix-icons" { nativeBuildInputs = [ brotli ]; } ''
    mkdir -p "$out"
    brotli -dc ${iconArchive} | tar -xf - --strip-components=3 -C "$out" files/share/icons
  '';
  installIcons = ''
    ln -s ${icons} "$out/share/icons"
  '';
in
finalAttrs:
let
  installPayload = ''
    mkdir -p "$app"
    brotli --decompress < ${finalAttrs.src} | tar -x --strip-components=1 -C "$app" files
    # Older ARM64 distros share the x86-64 name; newer ones ship DiscordDevelopment
    hostPath="$app/bin/${host}"
    if [[ ! -x "$hostPath" ]]; then
      hostPath="$app/bin/DiscordDevelopment"
      if [[ ! -x "$hostPath" ]]; then
        echo "Phoenix payload has no executable host in bin/" >&2
        exit 1
      fi
      ln -s DiscordDevelopment "$app/bin/${host}"
    fi
    ${lib.optionalString patchStandalone ''
      bun ${./patch/patch.ts} ${patcher} "$hostPath" ${hostAbi}
      phoenix-patch-expiry "$hostPath"
    ''}
  '';
in
lib.recursiveUpdate
  {
    passthru.desktopItem = makeDesktopItem {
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
  }
  (
    if useFHSEnv then
      {
        passthru.payload =
          runCommand "${finalAttrs.pname}-payload-${finalAttrs.version}"
            {
              inherit (finalAttrs) pname version;
              meta = { inherit (finalAttrs.meta) license platforms sourceProvenance; };
              nativeBuildInputs = payloadInputs;
            }
            ''
              app="$out"
              ${installPayload}
            '';

        profile = ''
          export GIO_EXTRA_MODULES=/usr/lib/gio/modules''${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}
        '';

        runScript =
          lib.optionalString (
            sunbird != null
          ) ''env LD_PRELOAD="${sunbird}/lib/libphoenix.so''${LD_PRELOAD:+:$LD_PRELOAD}" ''
          + lib.escapeShellArgs ([ "${finalAttrs.passthru.payload}/bin/${host}" ] ++ commandLineArgs);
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
          ++ [ p.mesa ];

        extraInstallCommands = ''
          mkdir -p "$out/share"
          ln -s ${finalAttrs.passthru.desktopItem}/share/applications "$out/share/applications"
          ln -s ${finalAttrs.passthru.payload}/share/doc "$out/share/doc"
          ${installIcons}
        '';
      }
    else
      (callPackage ./native.nix {
        inherit
          commandLineArgs
          host
          sunbird
          installIcons
          installPayload
          payloadInputs
          ;
        runtime = runtimeFor pkgs;
      })
        finalAttrs
  )
