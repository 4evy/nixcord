{ lib }:
let
  release = branch: desktopName: {
    inherit branch desktopName;
    pname = if branch == "stable" then "discord" else "discord-${branch}";
    configDirName = lib.trivial.pipe desktopName [
      (lib.strings.replaceString " " "")
      lib.strings.toLower
    ];
  };
  # Preserve the order used in the option documentation and update commands
  releases = [
    (release "stable" "Discord")
    (release "ptb" "Discord PTB")
    (release "canary" "Discord Canary")
    (release "development" "Discord Development")
  ];
in
{
  inherit releases;
  byBranch = lib.attrsets.genAttrs' releases (item: lib.attrsets.nameValuePair item.branch item);

  # Activation and the launcher's staging step must write the same flags
  disabledUpdateSettings = {
    SKIP_HOST_UPDATE = true;
    SKIP_MODULE_UPDATE = true;
    USE_NEW_UPDATER = false;
  };
}
