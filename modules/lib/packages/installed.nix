{ lib }:
let
  inherit (import ../discord.nix { inherit lib; }) getDiscordBranches;

  mkInstalledPackages =
    cfg: finalPackages:
    lib.lists.optionals (cfg.discord.electron.enable && cfg.discord.electron.installPackage) (
      lib.attrsets.attrVals (getDiscordBranches cfg) finalPackages.discordBranches
    )
    ++ lib.lists.optional (
      cfg.discord.phoenix.enable && cfg.discord.phoenix.installPackage
    ) finalPackages.phoenix
    ++
      lib.lists.concatMap
        (
          name:
          lib.lists.optional (
            cfg.${name}.enable && cfg.${name}.installPackage && finalPackages.${name} != null
          ) finalPackages.${name}
        )
        [
          "vesktop"
          "equibop"
          "goofcord"
          "dorion"
          "legcord"
        ];

in
{
  inherit mkInstalledPackages;
}
