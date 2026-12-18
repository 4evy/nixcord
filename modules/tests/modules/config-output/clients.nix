{ testLib }:

let
  common = import ./common.nix { inherit testLib; };
  inherit (common)
    baseConfig
    recursiveUpdate
    ;
  inherit (testLib) lib pkgs;
  stubDiscordPackage = pkgs.runCommand "discord-stub" { } "mkdir $out" // {
    passthru.commandLineArgsAsList = true;
    override =
      lib.trivial.setFunctionArgs
        (
          args:
          pkgs.runCommand "discord-final-stub" { } "mkdir $out"
          // {
            passthru.overrideArgs = args;
          }
        )
        {
          branch = true;
          commandLineArgs = true;
          equicord = true;
          vencord = true;
          withEquicord = true;
          withKrisp = true;
          withOpenASAR = true;
          withVencord = true;
        };
  };
  stubDiscordPackageWithoutKrisp = pkgs.runCommand "discord-no-krisp-stub" { } "mkdir $out" // {
    passthru.commandLineArgsAsList = true;
    override =
      lib.trivial.setFunctionArgs
        (
          args:
          assert !(args ? withKrisp);
          pkgs.runCommand "discord-no-krisp-final-stub" { } "mkdir $out"
          // {
            passthru.overrideArgs = args;
          }
        )
        {
          branch = true;
          commandLineArgs = true;
          equicord = true;
          vencord = true;
          withEquicord = true;
          withOpenASAR = true;
          withVencord = true;
        };
  };
  stubDiscordPackageWithStringArgs = pkgs.runCommand "discord-string-args-stub" { } "mkdir $out" // {
    override =
      lib.trivial.setFunctionArgs
        (
          args:
          pkgs.runCommand "discord-string-args-final-stub" { } "mkdir $out"
          // {
            passthru.overrideArgs = args;
          }
        )
        {
          branch = true;
          commandLineArgs = true;
          equicord = true;
          vencord = true;
          withEquicord = true;
          withOpenASAR = true;
          withVencord = true;
        };
  };
  stubVesktopPackage = pkgs.runCommand "vesktop-stub" { } "mkdir $out" // {
    override =
      args:
      pkgs.runCommand "vesktop-final-stub" { } "mkdir $out"
      // {
        passthru.overrideArgs = args;
      };
  };
  stubEquicordPackage = pkgs.runCommand "equicord-stub" { } "mkdir --parents $out/equibop" // {
    overrideAttrs =
      f:
      let
        attrs = f {
          postPatch = "";
          postInstall = "";
        };
      in
      pkgs.runCommand "equicord-final-stub" { } "mkdir --parents $out/equibop" // attrs;
  };
  stubEquibopPackage = lib.customisation.makeOverridable (
    {
      withMiddleClickScroll ? false,
    }:
    pkgs.runCommand "equibop-stub" {
      passthru.withMiddleClickScroll = withMiddleClickScroll;
    } "mkdir $out"
    // {
      postPatch = "";
      postFixup = "";
    }
  ) { };
  stubGoofcordPackage = pkgs.runCommandLocal "goofcord-stub" { } "mkdir $out";
in
{
  "vencord is disabled by default" =
    let
      config = testLib.eval.hm {
        enable = true;
        discord.electron.enable = true;
        discord.electron.package = stubDiscordPackage;
      };
      overrideArgs = config.programs.nixcord.finalPackage.discord.passthru.overrideArgs;
    in
    assert config.programs.nixcord.discord.electron.clientMod == null;
    assert !overrideArgs.withVencord;
    assert !overrideArgs.withEquicord;
    true;

  "equicord enables without explicit vencord disable" =
    let
      config = testLib.eval.hm {
        enable = true;
        discord.electron.enable = true;
        discord.electron.package = stubDiscordPackage;
        discord.electron.clientMod = "equicord";
      };
      overrideArgs = config.programs.nixcord.finalPackage.discord.passthru.overrideArgs;
    in
    assert !overrideArgs.withVencord;
    assert overrideArgs.withEquicord == true;
    assert lib.strings.hasSuffix "Equicord" (toString config.programs.nixcord.configDir);
    true;

  "discord settings are generated when non-empty" =
    let
      config = testLib.eval.hm (
        recursiveUpdate baseConfig {
          discord.electron.settings = {
            BACKGROUND_COLOR = "#2c2d32";
            USE_NEW_UPDATER = true;
          };
        }
      );
      settingsJson = testLib.output.homeFileSource config "/home/testuser/.config/discord/settings.json";
    in
    assert !(builtins.hasAttr "/home/testuser/.config/discord/settings.json" config.home.file);
    assert config.home.activation ? discord-settings;
    ''
      ${testLib.output.json settingsJson ''. == {"BACKGROUND_COLOR":"#2c2d32","USE_NEW_UPDATER":true}''}
    '';

  "optional modules are omitted from both downloads and the installed manifest" =
    if
      !builtins.elem pkgs.stdenv.hostPlatform.system [
        "aarch64-darwin"
        "x86_64-linux"
      ]
    then
      true
    else
      let
        config = testLib.eval.hm {
          enable = true;
          discord.electron = {
            enable = true;
            dispatch.enable = false;
            ndi.enable = false;
          };
        };
        package = config.programs.nixcord.finalPackage.discord;
      in
      assert !(config.home.activation ? disableDiscordUpdates);
      assert !(config.home.activation ? fixDiscordModules);
      assert builtins.attrNames package.moduleSrcs == builtins.attrNames package.moduleVersions;
      assert package.moduleSrcs ? discord_voice;
      builtins.all (name: !(builtins.hasAttr name package.moduleSrcs)) [
        "discord_ndi"
        "discord_dispatch"
        "discord_cloudsync"
      ];

  "macOS warns only when installing the same channel twice" =
    if !pkgs.stdenv.hostPlatform.isDarwin then
      true
    else
      let
        warns =
          branches: installPackage:
          let
            config = testLib.eval.hm {
              enable = true;
              discord.electron = {
                enable = true;
                inherit branches;
              };
              discord.phoenix = {
                enable = true;
                inherit installPackage;
              };
            };
          in
          builtins.any (lib.strings.hasInfix "Launch Services") config.warnings;
      in
      warns [ "stable" "canary" ] true && !warns [ "stable" ] true && !warns [ "canary" ] false;

  "Discord packages without list support receive shell-escaped commandLineArgs" =
    let
      commandLineArgs = [
        "--simple"
        "--flag=value with spaces"
        "--quote=\"value\""
      ];
      config = testLib.eval.hm (
        recursiveUpdate baseConfig {
          discord.electron = {
            package = stubDiscordPackageWithStringArgs;
            inherit commandLineArgs;
          };
        }
      );
      overrideArgs = config.programs.nixcord.finalPackage.discord.passthru.overrideArgs;
    in
    assert overrideArgs.commandLineArgs == lib.strings.escapeShellArgs commandLineArgs;
    true;

  "discord custom package does not receive disabled krisp override" =
    let
      config = testLib.eval.hm (
        recursiveUpdate baseConfig {
          discord.electron = {
            package = stubDiscordPackageWithoutKrisp;
            clientMod = "equicord";
          };
        }
      );
      overrideArgs = config.programs.nixcord.finalPackage.discord.passthru.overrideArgs;
    in
    assert !(overrideArgs ? withKrisp);
    assert overrideArgs.withEquicord == true;
    true;

  "discord krisp option passes krisp override when enabled" =
    let
      config = testLib.eval.hm (
        recursiveUpdate baseConfig {
          discord.electron = {
            package = stubDiscordPackage;
            krisp.enable = true;
          };
        }
      );
      overrideArgs = config.programs.nixcord.finalPackage.discord.passthru.overrideArgs;
    in
    assert overrideArgs.withKrisp == true;
    true;

  "vesktop package options reach its override" =
    let
      config = testLib.eval.hm {
        enable = true;
        vesktop = {
          enable = true;
          package = stubVesktopPackage;
          useSystemVencord = false;
          autoscroll.enable = true;
        };
      };
      overrideArgs = config.programs.nixcord.finalPackage.vesktop.passthru.overrideArgs;
    in
    assert overrideArgs.withSystemVencord == false;
    assert overrideArgs.withMiddleClickScroll == true;
    assert overrideArgs.vencord != null;
    true;

  "equibop uses patched system Equicord by default" =
    let
      config = testLib.eval.hm {
        enable = true;
        equicord.package = stubEquicordPackage;
        equibop = {
          enable = true;
          package = stubEquibopPackage;
        };
      };
      inherit (config.programs.nixcord.finalPackage) equibop;
      inherit (config._moduleTest.common.packages) equicord;
      postPatch = builtins.unsafeDiscardStringContext equibop.postPatch;
      equicordAsar = builtins.unsafeDiscardStringContext "${equicord}/equibop.asar";
    in
    assert lib.strings.hasInfix "src/main/vencordDir.ts src/main/constants.ts" postPatch;
    assert lib.strings.hasInfix "could not find Equibop Equicord asar path to patch" postPatch;
    assert lib.strings.hasInfix equicordAsar postPatch;
    true;

  "equibop can keep bundled Equicord" =
    let
      config = testLib.eval.hm {
        enable = true;
        equibop = {
          enable = true;
          package = stubEquibopPackage;
          useSystemEquicord = false;
        };
      };
      inherit (config.programs.nixcord.finalPackage) equibop;
      postPatch = builtins.unsafeDiscardStringContext equibop.postPatch;
    in
    assert !(lib.strings.hasInfix "equicordPatchTarget" postPatch);
    true;

  "equibop autoscroll reaches its package override" =
    let
      config = testLib.eval.hm {
        enable = true;
        equibop = {
          enable = true;
          package = stubEquibopPackage;
          useSystemEquicord = false;
          autoscroll.enable = true;
        };
      };
    in
    assert config.programs.nixcord.finalPackage.equibop.passthru.withMiddleClickScroll;
    true;

  "goofcord uses local system mod assets and injects declarative settings" =
    let
      config = testLib.eval.hm {
        enable = true;
        quickCss = "body { color: purple; }";
        config = {
          useQuickCss = true;
          enabledThemes = [ "regression.css" ];
          themes.regression = "body { background: black; }";
          plugins.alwaysAnimate.enable = true;
        };
        goofcord = {
          enable = true;
          installPackage = false;
          package = stubGoofcordPackage;
          autoscroll.enable = true;
          settings = {
            minimizeToTray = true;
            assets = {
              FromSettings = "https://example.invalid/from-settings.js";
              Precedence = "https://example.invalid/from-settings-precedence.js";
              ClientMod = "https://example.invalid/attempted-override.js";
            };
          };
          extraAssets = {
            Custom = "https://example.invalid/custom.js";
            Precedence = "https://example.invalid/from-extra-assets.js";
          };
        };
      };
      cfg = config.programs.nixcord;
      goofcordJson = testLib.output.homeActivationSource config "goofcord-settings";
      modSettings = builtins.fromJSON config._moduleTest.common.configs.goofcordModSettings;
      bootstrap = config._moduleTest.common.configs.goofcordSettingsBootstrapText;
      fileNames = map (spec: spec.name) config._moduleTest.common.fileSpecs;
    in
    assert toString cfg.finalPackage.goofcord != toString stubGoofcordPackage;
    assert modSettings.plugins.AlwaysAnimate.enabled == true;
    assert lib.strings.hasInfix "VencordSettings" bootstrap;
    assert builtins.all (name: builtins.elem name fileNames) [
      "goofcord-settings"
      "goofcord-pre-vencord"
      "goofcord-post-vencord"
      "goofcord-client-mod-js"
      "goofcord-client-mod-css"
      "goofcord-quick-css"
      "goofcord-themes"
    ];
    ''
      ${testLib.output.json goofcordJson ''
        .minimizeToTray == true
        and .autoscroll == true
        and .assets.Custom == "https://example.invalid/custom.js"
        and .assets.FromSettings == "https://example.invalid/from-settings.js"
        and .assets.Precedence == "https://example.invalid/from-extra-assets.js"
        and (.assets.PreVencord | startswith("/nix/store/"))
        and (.assets.ClientMod | endswith("/clientMod.js"))
        and (.managedFiles | contains(["PreVencord.js", "PostVencord.js", "ClientMod.js", "ClientModStyles.css", "QuickCSS.css", "Themes.css", "NixcordPreVencord.js", "NixcordPostVencord.js", "NixcordClientMod.js", "NixcordClientModStyles.css", "NixcordQuickCSS.css", "NixcordThemes.css", "Vencord.js", "VencordStyles.css", "Equicord.js", "EquicordStyles.css"]))
      ''}
    '';

  "goofcord can use Equicord and filters incompatible plugins" =
    let
      inherit (testLib.fixtures.plugins) firstEquicordOnly firstVencordOnly;
      config = testLib.eval.hm {
        enable = true;
        goofcord = {
          enable = true;
          installPackage = false;
          package = stubGoofcordPackage;
          clientMod = "equicord";
        };
        config.plugins = {
          ${firstEquicordOnly}.enable = true;
          ${firstVencordOnly}.enable = true;
        };
      };
      common = config._moduleTest.common;
      modSettings = builtins.fromJSON common.configs.goofcordModSettings;
      equicordPluginKey = builtins.head (
        builtins.attrNames (common.mkVencordCfg { plugins.${firstEquicordOnly}.enable = true; }).plugins
      );
      vencordPluginKey = builtins.head (
        builtins.attrNames (common.mkVencordCfg { plugins.${firstVencordOnly}.enable = true; }).plugins
      );
    in
    assert modSettings.plugins.${equicordPluginKey}.enabled == true;
    assert !(builtins.hasAttr vencordPluginKey modSettings.plugins);
    assert lib.strings.hasInfix "EquicordSettings" common.configs.goofcordSettingsBootstrapText;
    true;

  "dorion defaults to nixpkgs package" =
    let
      config = testLib.eval.hm {
        enable = true;
        dorion.enable = true;
      };
    in
    assert toString config.programs.nixcord.dorion.package == toString pkgs.dorion;
    true;

  "goofcord defaults to the bundled package" =
    let
      config = testLib.eval.hm {
        enable = true;
        goofcord = {
          enable = true;
          installPackage = false;
        };
      };
      cfg = config.programs.nixcord;
    in
    assert cfg.goofcord.package.drvPath == (pkgs.callPackage ../../../../pkgs/goofcord { }).drvPath;
    assert builtins.elem pkgs.stdenv.hostPlatform.system cfg.finalPackage.goofcord.meta.platforms;
    true;
}
