{
  config,
  lib,
  pkgs,
  clientPackages ? { },
  ...
}:
let
  inherit (import ../lib/discord.nix { inherit lib; }) packageSupportsOverride;
  branchType = lib.types.enum [
    "stable"
    "ptb"
    "canary"
    "development"
  ];
  jsonFormat = pkgs.formats.json { };
  vencordPackage = pkgs.callPackage ../../pkgs/vencord { };
  equicordPackage = pkgs.callPackage ../../pkgs/equicord { };
  openasarPackage = pkgs.openasar;
  selectedClientPackages = if config.programs.nixcord.useGlobalPkgs then { } else clientPackages;

in
{
  options.programs.nixcord.discord = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to manage Discord. Set to false when you only want an alternative client such as Vesktop or GoofCord.";
      example = false;
    };
    installPackage = lib.options.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to install the final Discord package.";
    };
    phoenix = {
      enable = lib.options.mkEnableOption "Discord Phoenix, the standalone native client for eligible accounts";
      patch.enable = lib.options.mkEnableOption ''
        the standalone Discord Phoenix account access and build expiry patches.
        This option has no effect when Sunbird is enabled
      '';
      package = lib.options.mkPackageOption pkgs "discord-phoenix" { } // {
        default =
          selectedClientPackages.discord-phoenix or (pkgs.callPackage ../../pkgs/discord/phoenix {
            sunbird = null;
          });
        defaultText = lib.options.literalExpression "pkgs.callPackage ../../pkgs/discord/phoenix { sunbird = null; }";
        description = ''
          The native Phoenix client does not load Discord's Electron mods or
          settings. Set `discord.enable = false` to install Phoenix alone.
          Standalone Phoenix defaults to Canary where available, and Development
          on Linux ARM64. Select a channel with `discord-phoenix-canary`,
          `discord-phoenix-development`, `discord-phoenix-ptb`, or
          `discord-phoenix-stable`. Sunbird uses its own compatibility pin.
        '';
      };
      sunbird = {
        enable = lib.options.mkEnableOption "the Sunbird plugin runtime for Discord Phoenix";
        package = lib.options.mkPackageOption pkgs "sunbird" { } // {
          default = selectedClientPackages.sunbird or (pkgs.callPackage ../../pkgs/sunbird { });
          defaultText = lib.options.literalExpression "pkgs.callPackage ../../pkgs/sunbird { }";
          description = "Sunbird runtime library to load into Phoenix.";
        };
        plugins = lib.options.mkOption {
          type = lib.types.addCheck (lib.types.attrsOf lib.types.path) (
            plugins:
            builtins.all (name: builtins.match "[A-Za-z0-9_-]+" name != null) (builtins.attrNames plugins)
          );
          default = { };
          example = lib.options.literalExpression "{ word-count = ./word-count.js; }";
          description = ''
            Bundled JavaScript plugin files keyed by Sunbird plugin name (letters,
            digits, hyphens, and underscores). These are native Phoenix plugins,
            not Vencord plugins. Manage their settings in Sunbird.
          '';
        };
        pluginsDir = lib.options.mkOption {
          type = lib.types.path;
          default =
            if pkgs.stdenv.hostPlatform.isDarwin then
              "${config.programs.nixcord.homeDirectory}/Library/Application Support/libdiscord/sunbird/plugins"
            else
              "${config.programs.nixcord.homeDirectory}/.local/share/discord-phoenix/sunbird/plugins";
          defaultText = lib.options.literalMD "Sunbird's desktop plugin directory (under `xdg.dataHome` on Linux with Home Manager).";
          description = "Where Nixcord installs plugin bundles. Override this if you set `PHOENIX_HOME` or `LIBDISCORD_DATA_DIR` when launching Phoenix.";
        };
      };
    };
    package = lib.options.mkPackageOption pkgs "Discord" { default = "discord"; } // {
      default =
        selectedClientPackages.discord or (pkgs.callPackage ../../pkgs/discord {
          openasar = selectedClientPackages.openasar or openasarPackage;
        });
      defaultText = lib.options.literalExpression "pkgs.callPackage ../../pkgs/discord { }";
      description = ''
        The Discord package to install. By default, Nixcord packages the pinned
        Discord host and native modules directly rather than overriding
        nixpkgs' Discord package. It supports x86_64 Linux without an FHS
        environment and Apple silicon macOS with a signed native launcher.
        Host and module updates are managed by Nix, not Discord's updater.

        To pin another release, use the package's `source` override with one
        platform and branch record from
        [the source manifest](https://github.com/4evy/nixcord/blob/main/pkgs/discord/sources/sources.json).
        The record includes `version`, `distro`, and all `modules` for that
        release. This updates the host, native modules, and staged versions
        together. Overriding only `src` leaves the old modules pinned.
        `withKrisp` still controls whether Krisp is fetched and installed.
        Setting `source = null` restores the selected branch's bundled pin.
      '';
    };
    branches = lib.options.mkOption {
      type = lib.types.nonEmptyListOf branchType;
      default = [ "stable" ];
      apply = lib.lists.unique;
      description = ''
        The Discord branches to install and manage simultaneously. All selected
        branches use the same Vencord or Equicord configuration and Discord
        package options. The first branch is exposed as `finalPackage.discord`
        and determines the default value of `discord.configDir`.
      '';
      example = [
        "stable"
        "ptb"
        "canary"
      ];
    };
    configDir = lib.options.mkOption {
      type = lib.types.path;
      description = "Settings directory for the first branch in `discord.branches`.";
    };
    appDataDir = lib.options.mkOption {
      type = lib.types.nullOr (lib.types.addCheck lib.types.str (lib.strings.hasPrefix "/"));
      default =
        if
          pkgs.stdenvNoCC.hostPlatform.isDarwin
          && packageSupportsOverride config.programs.nixcord.discord.package "appDataDir"
        then
          "${config.programs.nixcord.homeDirectory}/Library/Application Support/nixcord"
        else
          null;
      defaultText = lib.options.literalExpression ''
        if pkgs.stdenvNoCC.hostPlatform.isDarwin && packageSupportsAppDataDir then
          "''${config.programs.nixcord.homeDirectory}/Library/Application Support/nixcord"
        else null
      '';
      description = ''
        Base directory for Discord profiles on macOS. Discord appends its branch
        name (discord, discordptb, discordcanary, or discorddevelopment).
        Existing profiles are copied here automatically before activation or
        first launch. The original profiles are retained. Quit Discord before
        migrating; macOS 27 may require permission to read the old profile.
        The default avoids macOS 27's vendor-protected Discord data directory.
        Only supported by Nixcord's Discord package on macOS. Null uses the
        legacy location in modules. An explicit discord.configDir takes
        precedence and must end with the primary branch's directory name.
      '';
    };
    vencord = {
      enable = lib.options.mkEnableOption "Vencord for Discord";
      package = lib.options.mkPackageOption pkgs "Vencord" { default = "vencord"; } // {
        default = selectedClientPackages.vencord or vencordPackage;
        defaultText = lib.options.literalExpression "pkgs.callPackage ../../pkgs/vencord { }";
      };
    };
    equicord = {
      enable = lib.options.mkEnableOption "Equicord for Discord";
      package = lib.options.mkPackageOption pkgs "Equicord" { default = "equicord"; } // {
        default = selectedClientPackages.equicord or equicordPackage;
        defaultText = lib.options.literalExpression "pkgs.callPackage ../../pkgs/equicord { }";
      };
    };
    silenceNoModClientWarning = lib.options.mkOption {
      type = lib.types.bool;
      default = false;
      example = true;
      description = ''
        Suppress the warning about running Discord without Vencord or Equicord.
        Use this when you intentionally want Discord without a mod.
      '';
    };
    openASAR.enable = lib.options.mkEnableOption "OpenASAR for Discord" // {
      default = true;
    };
    krisp.enable = lib.options.mkEnableOption "Krisp noise cancellation" // {
      description = ''
        Whether to fetch and enable Krisp noise cancellation. Nixcord's Discord
        package omits the Krisp module entirely when this is disabled.
      '';
    };
    commandLineArgs = lib.options.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = ''
        Extra arguments passed to Discord at launch. Each list item is one
        argument. Direct overrides of Nixcord's Discord package on macOS also
        require a list of strings, not a shell command string.
      '';
      example = [
        "--enable-features=VaapiVideoDecoder,MiddleClickAutoscroll"
        "--ozone-platform-hint=auto"
        "--enable-wayland-ime"
      ];
    };
    settings = lib.options.mkOption {
      type = lib.types.attrsOf jsonFormat.type;
      default = { };
      description = "Native Discord preferences written to `settings.json`. Put mod and plugin settings in `programs.nixcord.config`.";
      example = {
        openasar.setup = true;
      };
    };
  };

}
