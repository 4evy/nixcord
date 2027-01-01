{
  lib,
  callPackage,
  cctools,
  ffmpeg_7-headless,
  python314,
  rcodesign,
  binaryName,
  layout,
  moduleSrcs,
  commandLineArgs,
  appDataDir,
  modDataDir,
  mod,
}:
finalAttrs:
let
  python = python314.withPackages (ps: [ ps.pyyaml ]);
  launcher = callPackage ./launcher {
    configuration = {
      directories = [
        {
          name = "DISCORD_USER_DATA_DIR";
          configured = appDataDir;
          suffix = "Library/Application Support/nixcord";
        }
      ]
      ++ lib.lists.optional (mod ? dataDirEnv) {
        name = mod.dataDirEnv;
        configured = modDataDir;
        suffix = lib.strings.removePrefix "/" mod.dataDirSuffix;
      };
      stage_modules = finalAttrs.stageModules;
      command_line_args = commandLineArgs;
      modules_dir = "../Resources/modules";
      target = "${binaryName}.unwrapped";
    };
  };
in
{
  passthru = { inherit launcher; };
  nativeBuildInputs = [
    python
    rcodesign
  ]
  ++ lib.lists.optional (moduleSrcs ? discord_ndi) cctools;
  dontStrip = true;

  postInstall =
    lib.strings.optionalString (moduleSrcs ? discord_ndi) ''
      # NDI dlopens the FFmpeg 7 ABI by dylib name rather than linking it
      install_name_tool -add_rpath "${ffmpeg_7-headless.lib}/lib" \
        "$out/${layout.modulesDir}/discord_ndi/libndi.dylib"
      rcodesign sign --config-file /dev/null "$out/${layout.modulesDir}/discord_ndi/libndi.dylib"
    ''
    # Redirect module data APIs only for modules shipped by the selected source
    +
      lib.strings.concatMapStrings
        (
          module:
          lib.strings.optionalString (builtins.hasAttr module moduleSrcs) ''
            printf '\n%s\n' "require('${./modules/redirect.cjs}')(module.exports, '${module}');" \
              >> "$out/${layout.modulesDir}/${module}/index.js"
          ''
        )
        [
          "discord_intents"
          "discord_notifications"
        ];

  postFixup = ''
    mv "$out/${layout.executable}" "$out/${layout.executable}.unwrapped"
    install --mode=755 ${lib.meta.getExe finalAttrs.passthru.launcher} "$out/${layout.executable}"
    ${python.interpreter} ${./launcher/signing.py} rcodesign "$out/${layout.appDir}" ${lib.strings.escapeShellArg binaryName}
  '';
}
