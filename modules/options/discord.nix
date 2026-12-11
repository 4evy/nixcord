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

  inherit (lib) types;
  checkSunbirdNames =
    entries:
    let
      invalid = builtins.filter (name: builtins.match "[A-Za-z0-9_-]+" name == null) (
        builtins.attrNames entries
      );
    in
    if invalid == [ ] then
      entries
    else
      throw "Invalid Sunbird names (use letters, digits, hyphens, and underscores): ${builtins.toJSON invalid}";
  sunbirdFile =
    suffixes:
    types.addCheck types.path (
      src: builtins.any (suffix: lib.hasSuffix suffix (toString src)) suffixes
    );
  sunbirdSetting = types.oneOf [
    types.bool
    types.number
    types.str
    (types.listOf types.str)
  ];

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
      installPackage = lib.options.mkOption {
        type = types.bool;
        default = true;
        description = "Whether to install the final Phoenix package. When false, it remains available as `finalPackage.phoenix`.";
      };
      configDir = lib.options.mkOption {
        type = types.path;
        default =
          if pkgs.stdenv.hostPlatform.isDarwin then
            "${config.programs.nixcord.homeDirectory}/Library/Application Support/libdiscord"
          else
            "${config.programs.nixcord.homeDirectory}/.local/share/discord-phoenix";
        defaultText = lib.options.literalMD ''
          Phoenix's platform data directory (on Linux, under Home Manager's
          `xdg.dataHome` or Hjem's `xdg.data.directory`).
        '';
        description = ''
          Phoenix data directory used to locate Sunbird's configuration. If
          your launcher sets `LIBDISCORD_DATA_DIR`, set this option to match.
          This does not move your profile or set the launcher's environment.
        '';
      };
      commandLineArgs = lib.options.mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = ''
          Extra arguments for the `discord-phoenix` launcher, one per list item.
          On macOS these only apply when launching from the command line.
          Electron-specific flags do not apply to Phoenix.
        '';
      };
      patch.enable = lib.options.mkEnableOption ''
        the standalone Discord Phoenix account access and build expiry patches.
        The patched client uses a separate compatibility pin and may lag
        behind the unpatched client. This option has no effect when Sunbird
        is enabled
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
        configDir = lib.options.mkOption {
          type = types.path;
          default = "${config.programs.nixcord.discord.phoenix.configDir}/sunbird";
          defaultText = lib.options.literalExpression ''"''${discord.phoenix.configDir}/sunbird"'';
          description = ''
            Sunbird's settings directory. Set this to match `PHOENIX_HOME` if
            your launcher sets it.
          '';
        };
        config = {
          plugins = lib.options.mkOption {
            type = types.attrsOf (
              types.submodule {
                freeformType = types.attrsOf sunbirdSetting;
                options.enable = lib.options.mkOption {
                  type = types.nullOr types.bool;
                  default = null;
                  description = ''
                    Set to true to bundle and enable the named catalog or custom
                    plugin, false to disable it, or null to leave its default
                    alone. Custom bundles are included regardless of this switch.
                  '';
                };
              }
            );
            apply = checkSunbirdNames;
            default = { };
            example = {
              call-timer.enable = true;
              desktop-themes = {
                enable = true;
                theme = "Midnight";
              };
            };
            description = ''
              Sunbird plugin choices keyed by Sunbird's plugin IDs (for example
              `call-timer`). Set `enable` and put plugin preferences alongside it
              using their Sunbird keys. When choices are set here, activation
              replaces Sunbird's `plugins.json`; edits made in Sunbird last
              until the next activation. Some plugins are platform-specific.
            '';
          };
          themes = lib.options.mkOption {
            type = types.attrsOf (sunbirdFile [
              ".theme.css"
              ".theme.json"
            ]);
            apply = checkSunbirdNames;
            default = { };
            example = lib.options.literalExpression "{ my-theme = ./my-theme.theme.css; }";
            description = ''
              Native Phoenix themes to copy into Sunbird's themes directory.
              Select a theme in Sunbird or set
              `config.plugins.desktop-themes.theme = "file:my-theme.theme.css"`
              with that plugin enabled. Electron themes and Quick CSS are not
              compatible. Removing a theme here does not delete its copy.
            '';
          };
        };
        userPlugins = lib.options.mkOption {
          type = types.attrsOf (sunbirdFile [
            ".js"
            ".wasm"
          ]);
          apply = checkSunbirdNames;
          default = { };
          example = lib.options.literalExpression "{ my-plugin = ./my-plugin.wasm; }";
          description = ''
            Compiled JavaScript (`.js`) or WebAssembly (`.wasm`) Sunbird bundles
            keyed by plugin ID. A custom bundle takes precedence over a catalog
            entry with the same ID. These are not Vencord or Equicord sources.
            Remove any copy already installed in Sunbird to use the bundled
            version.
          '';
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
