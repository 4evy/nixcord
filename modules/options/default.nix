{ lib, ... }:
{
  imports = [
    ./browser.nix
    ./discord.nix
    ./vesktop.nix
    ./equibop.nix
    ./goofcord.nix
    ./dorion.nix
    ./legcord.nix
    ./vencord-config.nix
    ./extra.nix
  ];

  options.programs.nixcord = {
    user = lib.options.mkOption {
      type = lib.types.nonEmptyStr;
      description = ''
        User whose client settings Nixcord manages. Home Manager and Hjem supply
        this automatically. Set it explicitly for NixOS or nix-darwin.
      '';
    };

    homeDirectory = lib.options.mkOption {
      type = lib.types.path;
      description = ''
        Home directory of the user named by `programs.nixcord.user`.
        On NixOS and nix-darwin, default client paths follow this value.
        Individual `configDir` options can override those defaults.
      '';
    };

    xdgConfigHome = lib.options.mkOption {
      type = lib.types.path;
      description = "Base directory for client configuration on Linux, normally the target user's `.config` directory.";
    };

    enable = lib.options.mkEnableOption "Nixcord client and plugin management";

    useGlobalPkgs = lib.options.mkOption {
      type = lib.types.bool;
      default = true;
      example = false;
      description = ''
        Build Nixcord-provided packages with the host's Nixpkgs package set.
        This reuses the package set already evaluated by Home Manager, Hjem,
        NixOS, or nix-darwin.

        Set to false to use Nixcord's pinned package set when supplied by the
        module entry point. Evaluating a second Nixpkgs instance uses more
        time and memory.
      '';
    };

    configDir = lib.options.mkOption {
      type = lib.types.path;
      description = ''
        Settings directory for Discord's selected mod. Moonlight always uses
        `moonlight-mod` under Electron's application data directory.
        Other clients have their own `configDir` options.
      '';
    };

    finalPackage =
      let
        mkFinalOption =
          type: description:
          lib.options.mkOption {
            inherit type;
            readOnly = true;
            description = "The final ${description} (read-only).";
          };
        package = mkFinalOption lib.types.package;
        nullablePackage = mkFinalOption (lib.types.nullOr lib.types.package);
      in
      {
        discord = package "Discord package for the first configured branch";
        discordBranches = mkFinalOption (lib.types.attrsOf lib.types.package) "Discord packages keyed by configured branch";
        phoenix = nullablePackage "Discord Phoenix package, or null if disabled";
        vesktop = package "Vesktop package";
        equibop = nullablePackage "Equibop package, or null if unavailable";
        goofcord = nullablePackage "GoofCord package, or null if unavailable";
        dorion = package "Dorion package";
        legcord = package "Legcord package";
      };
  };
}
