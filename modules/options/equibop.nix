{ lib, ... }:
{
  imports = [
    (lib.modules.importApply ./mkVesktopLikeModule.nix {
      moduleName = "equibop";
      modName = "Equicord";
      nullPackageOnDarwin = true;
    })
  ];
}
