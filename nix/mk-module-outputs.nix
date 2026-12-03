{ file, getClientPackages }:
builtins.mapAttrs (
  _family: spec:
  let
    location = "${file}#${spec.output}";
    module =
      { config, pkgs, ... }:
      {
        _class = spec.class;
        _file = location;
        key = location;
        imports = [ spec.module ];
        _module.args.clientPackages = getClientPackages { inherit config pkgs; };
      };
  in
  {
    default = module;
    nixcord = module;
  }
) (import ./module-specs.nix)
