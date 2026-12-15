{ lib, ... }:
{
  imports = [
    (lib.modules.importApply ./mkVesktopLikeModule.nix {
      moduleName = "vesktop";
      modName = "Vencord";
    })
  ];
}
