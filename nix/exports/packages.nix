{ revision }:
let
  packagesFor = pkgs: import ../../pkgs { inherit pkgs revision; };
in
{
  inherit packagesFor;
  # Resolve dependencies before adding nixcord to the package set
  overlay = _final: prev: { nixcord = packagesFor prev; };
}
