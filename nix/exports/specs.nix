{
  homeModules = {
    class = "homeManager";
    module = ../../modules/hm;
    output = "homeModules.default";
  };
  hjemModules = {
    class = "hjem";
    module = ../../modules/hjem;
    output = "hjemModules.default";
  };
  nixosModules = {
    class = "nixos";
    module = ../../modules/nixos;
    output = "nixosModules.default";
  };
  darwinModules = {
    class = "darwin";
    module = ../../modules/darwin;
    output = "darwinModules.default";
  };
}
