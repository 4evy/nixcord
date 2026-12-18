{
  lib,
  stdenvNoCC,
  writeShellApplication,
  coreutils,
  findutils,
  flock,
  version,
  configDirName,
  stagedModuleVersions,
}:
writeShellApplication {
  name = "discord-stage-modules";
  runtimeInputs = [
    coreutils
    findutils
    flock
  ];
  # CI checks the source scripts; keep ShellCheck and its GHC dependency graph
  # out of Darwin package evaluation
  checkPhase = ''
    ${stdenvNoCC.shellDryRun} "$target"
  '';
  runtimeEnv = {
    DISCORD_STAGE_PLATFORM = if stdenvNoCC.hostPlatform.isDarwin then "darwin" else "linux";
    DISCORD_CONFIG_DIR_NAME = configDirName;
    DISCORD_VERSION = version;
    DISCORD_STAGED_MODULES = lib.trivial.pipe stagedModuleVersions [
      lib.attrsets.attrNames
      (lib.strings.concatStringsSep " ")
    ];
    DISCORD_INSTALLED_MODULES_JSON = lib.trivial.pipe stagedModuleVersions [
      (lib.attrsets.mapAttrs (_: moduleVersion: { installedVersion = moduleVersion; }))
      builtins.toJSON
    ];
  };
  text = builtins.readFile ./stage.sh;
}
