{ lib }:
let
  inherit (import ../../pkgs/discord/common.nix { inherit lib; })
    byBranch
    releases
    ;
  # Only legacy overrides still rely on settings to disable Discord's updater
  legacyUpdateSettings = {
    SKIP_HOST_UPDATE = true;
    SKIP_MODULE_UPDATE = true;
    USE_NEW_UPDATER = false;
  };
  branchDirName = lib.attrsets.mapAttrs (_: release: release.configDirName) byBranch;

  # functionArgs values describe defaults. Required arguments are supported too
  packageSupportsOverride =
    package: argument:
    lib.trivial.isFunction (package.override or null)
    && builtins.hasAttr argument (lib.trivial.functionArgs package.override);

  getDiscordBranches = cfg: cfg.discord.electron.branches;

  getPrimaryDiscordBranch = cfg: builtins.head (getDiscordBranches cfg);

  getDiscordConfigDir =
    cfg: branch:
    if branch == getPrimaryDiscordBranch cfg then
      toString cfg.discord.electron.configDir
    else
      "${builtins.dirOf (toString cfg.discord.electron.configDir)}/${branchDirName.${branch}}";

  getDiscordConfigDirs = cfg: map (getDiscordConfigDir cfg) (getDiscordBranches cfg);
in
{
  inherit
    byBranch
    releases
    branchDirName
    legacyUpdateSettings
    packageSupportsOverride
    getDiscordBranches
    getPrimaryDiscordBranch
    getDiscordConfigDir
    getDiscordConfigDirs
    ;
}
