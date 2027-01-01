<h1 align="center">
  <img src="https://4evy.github.io/nixcord/nixcord-logo.svg" width="96" alt="">
  <br>
  Nixcord
</h1>

<p align="center">
  Configure Discord clients, plugins, and themes with Nix.
</p>

<p align="center">
  <a href="https://4evy.github.io/nixcord/"><img src=".github/assets/read-docs.svg" alt="Read the Nixcord documentation" width="216"></a>
</p>

<p align="center">
  <a href="https://4evy.github.io/nixcord/#getting-started">Install</a> ·
  <a href="https://4evy.github.io/nixcord/#without-flakes">Without&nbsp;flakes</a> ·
  <a href="https://4evy.github.io/nixcord/#sec-options">Options</a> ·
  <a href="https://4evy.github.io/nixcord/#sec-converter">Converter</a>
</p>

## Binary cache

Nixcord’s optional binary cache lets Nix download prebuilt mods and other
packages instead of building them locally. Nix still downloads the Electron
or Phoenix client directly from Discord and patches it locally.

**1. Add the cache to Nix.** The URL tells Nix where to look. The public
key tells Nix to trust packages signed by Nixcord. Choose the configuration
that matches your installation.

**NixOS or nix-darwin:** Add this to your system configuration and rebuild
your system. The cache takes effect on subsequent builds.

```nix
nix.settings = {
  extra-substituters = [
    "https://github.com/4evy/nixcord/releases/download/nix-cache"
  ];
  extra-trusted-public-keys = [
    "nixcord-1:2M3lfHjqW+WLhAko6Gf36XPixO4BkMf/4cyytAHnIgA="
  ];
};
```

**Other Nix installations:** Add these lines to `~/.config/nix/nix.conf`
for single-user Nix. For multi-user Nix, use `/etc/nix/nix.conf` or your
installer’s custom configuration file and restart the Nix daemon.

```ini
extra-substituters = https://github.com/4evy/nixcord/releases/download/nix-cache
extra-trusted-public-keys = nixcord-1:2M3lfHjqW+WLhAko6Gf36XPixO4BkMf/4cyytAHnIgA=
```

**2. Match the cached packages.** By default, Nixcord uses your system’s
Nixpkgs. If you use a Nixcord flake module, add this alongside
`programs.nixcord.enable` and rebuild as usual:

```nix
programs.nixcord.useGlobalPkgs = false;
```

This selects the same Nixpkgs revision that Nixcord uses to build the cached
packages. It doesn’t change Nixpkgs for the rest of your system.

Nix needs an exact match for your platform and package inputs. If you use a
custom package or an older pin, or CI hasn’t published your build yet, Nix
builds the missing package locally.

## Choose your setup

Save one example as `nixcord.nix` next to `home.nix`, then follow the
[Home Manager quickstart](#home-manager-quickstart).
Nixcord enables no clients by default. You can enable Electron and Phoenix
together, or omit `clientMod` to run either without a mod.
[Upgrading an existing configuration?](https://4evy.github.io/nixcord/#sec-migration)

<details>
<summary><strong>Discord Phoenix + Sunbird</strong> · Call timer</summary>

Run Discord’s native client on Linux (x86-64 or ARM64) or Apple silicon macOS.
Sunbird shows your call duration and lets you press Ctrl+Enter to send
messages. Enter starts a new line.

```nix
{
  nixpkgs.config.allowUnfreePackages = [
    "discord-phoenix"
    "discord-phoenix-unwrapped"
    "discord-phoenix-payload" # Linux
    "discord-phoenix-icons" # Linux
    # "insert-dylib" # Uncomment on macOS
  ];

  programs.nixcord = {
    enable = true;
    discord.phoenix = {
      enable = true;
      clientMod = "sunbird";
    };
    config.plugins.sunbird = {
      call-timer.enable = true;
      ctrl-enter-send.enable = true;
    };
  };
}
```

[Phoenix setup guide](https://4evy.github.io/nixcord/#sec-phoenix) ·
[Browse Sunbird plugins](https://4evy.github.io/nixcord/?category=sunbird#sec-options)

<details>
<summary>Try Phoenix without installing it (optional)</summary>

Launch Phoenix with Sunbird and browse plugins in **User Settings → Sunbird
Settings**. This command does not apply the Home Manager example above.

```sh
nix run github:4evy/nixcord#discord-phoenix-sunbird
```

List the plugins Nixcord can bundle on your system, with descriptions:

```sh
nix eval --json github:4evy/nixcord#sunbird.pluginInfo
```

For plain Phoenix, run `nix run github:4evy/nixcord#discord-phoenix`.

</details>
</details>

<details>
<summary><strong>Discord Phoenix + Equicord-2</strong> · Call timer</summary>

Try the experimental native runtime on x86-64 Linux or Apple silicon macOS:

```sh
nix run github:4evy/nixcord#discord-phoenix-equicord
```

Choose Equicord instead of Sunbird. Phoenix has its own plugin options, separate
from Electron Equicord. Nixcord writes only the values you set. Raw keys such as
`"plugins.CallTimer.enabled"` in `discord.phoenix.equicord.settings` override
typed values. Omit both that option and `config.plugins.equicordPhoenix` to keep
in-app changes across rebuilds.

```nix
{
  nixpkgs.config.allowUnfreePackages = [
    "discord-phoenix"
    "discord-phoenix-unwrapped"
    "discord-phoenix-payload" # Linux
    "discord-phoenix-icons" # Linux
    # "insert-dylib" # Uncomment on macOS
  ];

  programs.nixcord = {
    enable = true;
    discord.phoenix = {
      enable = true;
      clientMod = "equicord";
    };
    config.plugins.equicordPhoenix.callTimer = {
      enable = true;
      format = "human";
      showSeconds = true;
    };
  };
}
```

</details>

<details>
<summary><strong>Vencord</strong> · Spotify controls</summary>

Hover over the Spotify player above your Discord account panel to see the
playback controls. Works on x86-64 Linux and Apple silicon macOS.

```nix
{
  nixpkgs.config.allowUnfreePackages = [ "discord" ];

  programs.nixcord = {
    enable = true;
    discord.electron = {
      enable = true;
      clientMod = "vencord";
    };
    config.plugins.spotifyControls = {
      enable = true;
      hoverControls = true;
    };
  };
}
```

[Browse Vencord plugins](https://4evy.github.io/nixcord/?category=vencord#sec-options)

</details>

<details>
<summary><strong>Equicord</strong> · Audio visualizer</summary>

Play an audio attachment in Discord to see a purple waveform. Change the
hex color to match your theme. Works on x86-64 Linux and Apple silicon macOS.

```nix
{
  nixpkgs.config.allowUnfreePackages = [ "discord" ];

  programs.nixcord = {
    enable = true;
    discord.electron = {
      enable = true;
      clientMod = "equicord";
    };
    config.plugins.betterAudioPlayer = {
      enable = true;
      oscilloscopeSolidColor = true;
      oscilloscopeColor = "#a78bfa";
    };
  };
}
```

[Browse Equicord plugins](https://4evy.github.io/nixcord/?category=equicord#sec-options)

</details>

<details>
<summary><strong>Moonlight</strong> · Folder sidebar</summary>

Open server folders in a separate sidebar. Nixcord fetches enabled
[Moonlight](https://moonlight-mod.github.io/) extensions and their dependencies
from the pinned official registry. Core extensions ship with Moonlight.

```nix
{
  nixpkgs.config.allowUnfreePackages = [ "discord" ];

  programs.nixcord = {
    enable = true;
    discord.electron = {
      enable = true;
      clientMod = "moonlight";
    };
    config.plugins.moonlight.betterFolders = {
      enable = true;
      showFolderIcon = "never";
    };
  };
}
```

[Browse Moonlight extensions](https://4evy.github.io/nixcord/?category=moonlight#sec-options)
or list all manifests with
`nix eval --json github:4evy/nixcord#moonlight.pluginInfo`. Omit
`config.plugins.moonlight` and `moonlight.settings` to manage extensions in
Moonbase without replacing your settings on activation.

</details>

## Home Manager quickstart

Using Hjem, NixOS, or nix-darwin?
**[Get the example for your setup](https://4evy.github.io/nixcord/#getting-started)**

**1. Set up `flake.nix`.** Put it alongside `home.nix` and
[`nixcord.nix`](#choose-your-setup). Replace `sam` and `x86_64-linux`
with your username and system.

For an existing flake, add the `nixcord` input and the last two entries in
`modules`. If your `outputs` lists inputs by name, include `nixcord` there
and use `nixcord.homeModules.nixcord` in the list.

```nix
{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixcord.url = "github:4evy/nixcord";
  };

  outputs = inputs: {
    homeConfigurations.sam = inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
      modules = [
        ./home.nix
        inputs.nixcord.homeModules.nixcord
        ./nixcord.nix
      ];
    };
  };
}
```

<details>
<summary>Starting from scratch? Create a minimal <code>home.nix</code></summary>

Set your username and home directory. If you already use Home Manager,
keep your existing `home.stateVersion`.

```nix
{
  home.username = "sam";
  home.homeDirectory = "/home/sam";
  home.stateVersion = "26.11";
  programs.home-manager.enable = true;
}
```

</details>

**2. Apply your configuration.** If your flake is in Git, stage the new files
so Nix can see them. Run this from the flake directory, replacing `sam`
with the name under `homeConfigurations`.

```sh
home-manager switch --flake .#sam
```

<details>
<summary>First install without the <code>home-manager</code> command</summary>

Use this command in place of the one above.

```sh
nix run github:nix-community/home-manager/release-26.11 -- switch --flake .#sam
```

</details>

Reopen Discord or Phoenix to load your plugins.

**[Explore plugins and themes](https://4evy.github.io/nixcord/#sec-configuration)**

Vencord, Equicord, and Moonlight violate Discord’s terms of service. Read the
[Vencord FAQ](https://vencord.dev/support/) before using them.
