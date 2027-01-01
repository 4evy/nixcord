{
  name,
  displayName,
  enableDescription ? displayName,
  ...
}:
{ lib, options, ... }:
let
  # The configured package and its wrapped result have the same nullability
  inherit (options.programs.nixcord.${name}.package) type;
  availability = lib.strings.optionalString (type.check null) ", or null if unavailable";
in
{
  imports = [ ./${name}.nix ];

  options.programs.nixcord = {
    ${name} = {
      enable = lib.options.mkEnableOption enableDescription;
      installPackage = lib.options.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to install the final ${displayName} package.";
      };
    };
    finalPackage.${name} = lib.options.mkOption {
      inherit type;
      readOnly = true;
      description = "The final ${displayName} package${availability} (read-only).";
    };
  };
}
