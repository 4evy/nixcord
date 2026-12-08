{
  lib,
  stdenvNoCC,
  brotli,
  bun,
  makeDesktopItem,
  runCommand,
  callPackage,
  pkgs,
  useFHSEnv,
  patcher,
  sunbird,
}:
let
  appId = "com.discord.libdiscord";
  inherit (stdenvNoCC.hostPlatform) isx86_64;
  # x86-64 ships its host as bin/discord-phoenix, ARM64 as bin/DiscordDevelopment
  host = if isx86_64 then "discord-phoenix" else "DiscordDevelopment";
  hostAbi = if isx86_64 then "x86_64" else "arm64-v8a";
  runtimeFor = import ./linux-runtime.nix;
  payloadInputs = [ brotli ] ++ lib.optional (sunbird == null) bun;
in
finalAttrs:
let
  installPayload = ''
    mkdir -p "$app"
    brotli --decompress < ${finalAttrs.src} | tar -x --strip-components=1 -C "$app" files
    ${lib.optionalString (sunbird == null) ''
      bun ${./patch/patch.ts} ${patcher} "$app/bin/${host}" ${hostAbi}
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
      icon = if isx86_64 then "internet-chat" else appId;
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

        # Both distros provide this launcher, but use different names under bin/
        runScript =
          if sunbird == null then
            "${finalAttrs.passthru.payload}/DiscordDevelopment"
          else
            # Preload only in the final client exec, not in bwrap or the vendor shell
            ''env LD_PRELOAD="${sunbird}/lib/libphoenix.so''${LD_PRELOAD:+:$LD_PRELOAD}" ${finalAttrs.passthru.payload}/bin/${host}'';
        targetPkgs =
          p:
          let
            runtime = runtimeFor p;
          in
          runtime.linked ++ runtime.dlopen ++ runtime.gstPlugins ++ runtime.tools ++ [ p.mesa ];

        extraInstallCommands = ''
          mkdir -p "$out/share"
          ln -s ${finalAttrs.passthru.desktopItem}/share/applications "$out/share/applications"
          ln -s ${finalAttrs.passthru.payload}/share/doc "$out/share/doc"
          ${lib.optionalString (!isx86_64) ''
            ln -s ${finalAttrs.passthru.payload}/share/icons "$out/share/icons"
          ''}
        '';
      }
    else
      (callPackage ./native.nix {
        inherit
          host
          sunbird
          installPayload
          payloadInputs
          ;
        runtime = runtimeFor pkgs;
      })
        finalAttrs
  )
