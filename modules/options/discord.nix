{
  config,
  lib,
  options,
  pkgs,
  nixcordPackages,
  ...
}:
let
  inherit (import ../lib/discord.nix { inherit lib; }) packageSupportsOverride releases;
  pluginOptions = options.programs.nixcord.config.plugins;

  modPackage =
    name:
    lib.options.mkPackageOption nixcordPackages (lib.strings.toSentenceCase name) { default = name; }
    // {
      defaultText = lib.options.literalExpression "pkgs.callPackage ../../pkgs/${name} { }";
    };

  inherit (import ../lib/config/config.nix { inherit lib; })
    configFromOptions
    hasNonDefaultDefinition
    ;
  validateNames =
    kind: entries:
    let
      pattern = if kind == "plugin" then "[A-Za-z0-9_-]{1,64}" else "[A-Za-z0-9_-]+";
      invalid = builtins.filter (name: builtins.match pattern name == null) (builtins.attrNames entries);
      limit = lib.strings.optionalString (kind == "plugin") "up to 64 ";
    in
    if invalid == [ ] then
      entries
    else
      throw "Invalid Sunbird ${kind} names (use ${limit}letters, digits, hyphens, and underscores): ${builtins.toJSON invalid}";

  mkSunbirdEntriesOption =
    kind:
    {
      elemType,
      example,
      description,
    }:
    lib.options.mkOption {
      inherit example description;
      type = lib.types.attrsOf elemType;
      default = { };
      apply = validateNames kind;
    };
  sunbirdFile =
    suffixes:
    lib.types.addCheck lib.types.path (
      src: builtins.any (suffix: lib.strings.hasSuffix suffix (toString src)) suffixes
    );
  jsonAttrs = lib.types.attrsOf lib.types.json;

in
{
  options.programs.nixcord = {
    vencord.package = modPackage "vencord";
    equicord.package = modPackage "equicord";
    moonlight.package = modPackage "moonlight";
    moonlight.settings = lib.options.mkOption {
      type = jsonAttrs;
      default = { };
      example.loggerLevel = "debug";
      description = ''
        Raw Moonlight settings, merged over `config.plugins.moonlight`.
        Use `extensions` for third-party entries and `devSearchPaths` for
        additional extension directories. Nixcord prepends the store paths
        of enabled official extensions. Configuring either option replaces
        each selected branch's writable JSON file on activation. Omit both
        to keep in-app changes across rebuilds.
      '';
    };

    config.plugins.moonlight = import ../plugins/options/moonlight.nix {
      inherit lib;
      option = pluginOptions.moonlight;
    };

    config.plugins.sunbird = import ../plugins/options/sunbird.nix {
      inherit lib;
      validateNames = validateNames "plugin";
      option = pluginOptions.sunbird;
    };
    config.plugins.equicordPhoenix = lib.options.mkOption {
      type = lib.types.submodule {
        options = import ../plugins/options/phoenix.nix { inherit lib; };
      };
      default = { };
      apply =
        value:
        let
          declared = pluginOptions.equicordPhoenix.valueMeta.configuration.options;
        in
        configFromOptions hasNonDefaultDefinition (builtins.intersectAttrs value declared);
      description = ''
        Typed Equicord-2 plugins for Discord Phoenix. Only explicitly set values
        are written. Raw `discord.phoenix.equicord.settings` take precedence.
      '';
    };

    discord.phoenix = {
      enable = lib.options.mkEnableOption "Discord Phoenix, the standalone native client for eligible accounts";
      clientMod = lib.options.mkOption {
        type = lib.types.nullOr (
          lib.types.enum [
            "sunbird"
            "equicord"
          ]
        );
        default = null;
        example = "sunbird";
        description = ''
          Load Sunbird or experimental Equicord-2 into Phoenix, or neither
          when null. Equicord-2 supports x86-64 Linux and Apple silicon macOS.
          Configure plugins in `config.plugins.sunbird` or `config.plugins.equicordPhoenix`.
        '';
      };
      installPackage = lib.options.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to install the final Phoenix package. When false, it remains available as `finalPackage.phoenix`.";
      };
      configDir = lib.options.mkOption {
        type = lib.types.path;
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
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = ''
          Extra arguments for the `discord-phoenix` launcher, one per list item.
          On macOS these only apply when launching from the command line.
          Electron-specific flags do not apply to Phoenix.
        '';
      };
      patch.enable = lib.options.mkEnableOption ''
        the account access and build expiry patches for standalone Phoenix
        or Phoenix with Equicord-2. The patched client uses a separate
        compatibility pin and may lag behind the unpatched client.
        This option has no effect when Sunbird is enabled
      '';
      package = lib.options.mkOption {
        type = lib.types.package;
        default = nixcordPackages.discord-phoenix;
        defaultText = lib.options.literalExpression "pkgs.callPackage ../../pkgs/discord/phoenix { sunbird = null; }";
        description = ''
          The native Phoenix client does not load Discord's Electron mods or
          settings. On macOS, install only one client per channel to avoid
          conflicting bundle identifiers and `discord://` registrations.
          Standalone Phoenix defaults to Canary where available, and Development
          on Linux ARM64. Select a channel with `discord-phoenix-canary`,
          `discord-phoenix-development`, `discord-phoenix-ptb`, or
          `discord-phoenix-stable`. Sunbird uses its own compatibility pin.
        '';
      };
      equicord = {
        package = lib.options.mkOption {
          type = lib.types.package;
          default = nixcordPackages.equicord-phoenix;
          defaultText = lib.options.literalExpression "pkgs.callPackage ../../pkgs/equicord/phoenix.nix { }";
          description = ''
            Native Equicord library with embedded plugins. This is separate
            from `equicord.package`, which targets Electron and web clients.
          '';
        };
        configDir = lib.options.mkOption {
          type = lib.types.path;
          default = "${config.programs.nixcord.homeDirectory}/.local/share/equicord";
          defaultText = lib.options.literalMD ''
            `equicord` under the XDG data directory, normally `~/.local/share`.
          '';
          description = ''
            Equicord's data directory. If your launcher sets `EQUICORD_HOME`,
            set this to the same path.
          '';
        };
        settings = lib.options.mkOption {
          type = jsonAttrs;
          default = { };
          example."plugins.CallTimer.enabled" = true;
          description = ''
            Raw Equicord Phoenix settings. Quote flat, case-sensitive keys as
            in `settings/settings.json`. Raw values override `config.plugins.equicordPhoenix`.
            Only explicit values are written. Configuring either option
            replaces the writable file on activation; omit both to keep
            in-app changes. Electron's `equicordConfig` does not apply.
          '';
        };
      };
      sunbird = {
        package = lib.options.mkOption {
          type = lib.types.package;
          default = nixcordPackages.sunbird;
          defaultText = lib.options.literalExpression "pkgs.callPackage ../../pkgs/sunbird { }";
          description = ''
            Sunbird runtime library to load into Phoenix. The default package
            exposes supported plugin IDs and descriptions in `pluginInfo`.
            Bundle catalog IDs and local files with
            `sunbird.withPlugins [ "call-timer" ./my-plugin.js ]`.
            Files use their filename without `.js` or `.wasm` as the plugin ID.
            Use `sunbird.withPlugins { custom = ./my-plugin.js; }` to choose
            an ID, or `sunbird.withPlugins (p: { inherit (p) call-timer; })`
            to select from the available plugins.
          '';
        };
        configDir = lib.options.mkOption {
          type = lib.types.path;
          default = "${config.programs.nixcord.discord.phoenix.configDir}/sunbird";
          defaultText = lib.options.literalExpression ''"''${discord.phoenix.configDir}/sunbird"'';
          description = ''
            Sunbird's settings directory. Set this to match `PHOENIX_HOME` if
            your launcher sets it.
          '';
        };
        themes =
          let
            pathType = sunbirdFile [
              ".theme.css"
              ".theme.json"
            ];
          in
          mkSunbirdEntriesOption "theme" {
            elemType =
              lib.types.coercedTo pathType
                (file: {
                  inherit file;
                })
                (
                  lib.types.submodule {
                    options = {
                      file = lib.options.mkOption {
                        type = pathType;
                        description = "Path to the `.theme.css` or `.theme.json` file.";
                      };
                      settings = lib.options.mkOption {
                        type = jsonAttrs;
                        default = { };
                        description = "Theme parameters to set.";
                      };
                    };
                  }
                );

            example = lib.options.literalExpression ''
              {
                theme-1 = {
                  file = ./my-theme.theme.css;
                  settings.accent_1 = "#ff0000";
                };
                theme-2 = ./my-theme.theme.css;
              }
            '';

            description = ''
              Native Phoenix themes to copy into Sunbird's themes directory and theme parameters to set.
              Select a theme in Sunbird or set
              `config.plugins.sunbird.desktop-themes.theme = "file:my-theme.theme.css"`
              with that plugin enabled. Electron themes and Quick CSS are not
              compatible. Removing a theme here does not delete its copy.
              If `discord.phoenix.sunbird.themes.<name>.settings` is set, Sunbird's `themes.json` will be replaced on activation.
            '';
          };
        userPlugins = mkSunbirdEntriesOption "plugin" {
          elemType = lib.types.path;
          example = lib.options.literalExpression "{ my-plugin = ./my-plugin.wasm; }";
          description = ''
            Compiled JavaScript (`.js`) or WebAssembly (`.wasm`) Sunbird bundles
            keyed by plugin ID. Fetched files can omit the extension.
            A custom bundle takes precedence over a catalog entry with the
            same ID. These are not Vencord or Equicord sources.
            Remove any copy already installed in Sunbird to use the bundled
            version.
          '';
        };
      };
    };
    discord.electron = {
      enable = lib.options.mkEnableOption "Discord Electron";
      clientMod = lib.options.mkOption {
        type = lib.types.nullOr (
          lib.types.enum [
            "vencord"
            "equicord"
            "moonlight"
          ]
        );
        default = null;
        example = "vencord";
        description = ''
          Client mod for all selected Electron branches. Null loads no mod.
          OpenASAR is independent of this choice. Configure Moonlight extensions
          under `config.plugins.moonlight`.
        '';
      };
      installPackage = lib.options.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to install the configured Electron branches. When false, they remain available in `finalPackage.discordBranches`.";
      };
      package = lib.options.mkOption {
        type = lib.types.package;
        default = nixcordPackages.discord;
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
        type = lib.types.nonEmptyListOf (lib.types.enum (map (release: release.branch) releases));
        default = [ "stable" ];
        apply = lib.lists.unique;
        description = ''
          The Discord branches to install and manage simultaneously. All selected
          branches use the same client mod configuration and Discord
          package options. The first branch is exposed as `finalPackage.discord`
          and determines the default value of `discord.electron.configDir`.
        '';
        example = [
          "stable"
          "ptb"
          "canary"
        ];
      };
      configDir = lib.options.mkOption {
        type = lib.types.path;
        description = "Settings directory for the first branch in `discord.electron.branches`.";
      };
      appDataDir = lib.options.mkOption {
        type = lib.types.nullOr (lib.types.addCheck lib.types.str (lib.strings.hasPrefix "/"));
        default =
          if
            pkgs.stdenvNoCC.hostPlatform.isDarwin
            && packageSupportsOverride config.programs.nixcord.discord.electron.package "appDataDir"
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
          legacy location in modules. An explicit discord.electron.configDir takes
          precedence and must end with the primary branch's directory name.
        '';
      };
      openASAR.enable = lib.options.mkEnableOption "OpenASAR for Discord" // {
        default = true;
      };
      dispatch.enable = lib.options.mkOption {
        type = lib.types.bool;
        default = !pkgs.stdenv.hostPlatform.isLinux;
        defaultText = lib.options.literalMD "Disabled on Linux, enabled on macOS.";
        description = ''
          Include the legacy Dispatch and Cloud Sync modules together.
          On Linux this requires `dispatch.openSSL` because upstream links
          against the retired OpenSSL 1.1 ABI.
        '';
      };
      dispatch.openSSL = lib.options.mkOption {
        type = lib.types.nullOr lib.types.package;
        default = null;
        description = ''
          Explicit provider of libssl.so.1.1 and libcrypto.so.1.1 for Linux
          Dispatch. Nixcord does not ship an end-of-life OpenSSL release.
        '';
      };
      ndi.enable = lib.options.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Include Discord's NDI video module and its FFmpeg 7 runtime.";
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
        type = jsonAttrs;
        default = { };
        description = "Native Discord preferences written to `settings.json`. Put mod and plugin settings in `programs.nixcord.config`.";
        example = {
          openasar.setup = true;
        };
      };
    };
  };
}
