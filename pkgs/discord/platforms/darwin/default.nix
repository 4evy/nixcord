{
  lib,
  callPackage,
  cctools,
  darwin,
  ffmpeg_7-headless,
  python3,
  rcodesign,
  binaryName,
  layout,
  moduleSrcs,
  commandLineArgs,
  deployKrisp,
  appDataDir,
  modDataDir,
  mod,
}:
finalAttrs:
let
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
      deploy_krisp = deployKrisp;
      command_line_args = commandLineArgs;
      modules_dir = "../Resources/modules";
      target = "${binaryName}.unwrapped";
    };
  };
in
{
  nativeBuildInputs = [
    (python3.withPackages (ps: [ ps.pyyaml ]))
    rcodesign
  ]
  ++ lib.lists.optional (moduleSrcs ? discord_ndi) cctools;
  dontStrip = true;

  postInstall =
    lib.strings.optionalString (moduleSrcs ? discord_ndi) ''
      # NDI dlopens the FFmpeg 7 ABI by dylib name rather than linking it
      install_name_tool -add_rpath "${ffmpeg_7-headless.lib}/lib" \
        "$out/${layout.modulesDir}/discord_ndi/libndi.dylib"
      source ${darwin.signingUtils}
      sign "$out/${layout.modulesDir}/discord_ndi/libndi.dylib"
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
    install --mode=755 ${lib.meta.getExe launcher} "$out/${layout.executable}"
    python3 ${./launcher/signing.py} rcodesign "$out/${layout.appDir}" ${lib.strings.escapeShellArg binaryName}
  '';
}
