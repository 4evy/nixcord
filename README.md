<div align="center">

<img src="https://4evy.github.io/nixcord/nixcord-logo.svg" alt="Nixcord" width="240">

# Nixcord

Configure Discord clients, plugins, and themes with Nix.

Nixcord provides Home Manager, NixOS, and nix-darwin modules for Discord with
Vencord or Equicord, plus Vesktop, Equibop, GoofCord, Legcord, Dorion, and
browser extensions.

[![Flake Checks](https://github.com/4evy/nixcord/actions/workflows/check.yaml/badge.svg?branch=main)](https://github.com/4evy/nixcord/actions/workflows/check.yaml)
[![Docs](https://github.com/4evy/nixcord/actions/workflows/github-pages.yaml/badge.svg?branch=main)](https://4evy.github.io/nixcord/)
[![MIT License](https://img.shields.io/github/license/4evy/nixcord?style=flat-square)](https://github.com/4evy/nixcord/blob/main/LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/4evy/nixcord?style=flat-square&logo=github)](https://github.com/4evy/nixcord/stargazers)
[![Built with Nix](https://img.shields.io/badge/built%20with-Nix-5277C3?style=flat-square&logo=nixos&logoColor=white)](https://nixos.org/)

**[Website & docs](https://4evy.github.io/nixcord/)** ·
[Get started](#quickstart) · [Vencord plugins](#enable-vencord-plugins) ·
[Phoenix plugins](#discord-phoenix) ·
[Without flakes](#without-flakes)

</div>

> [!NOTE]
> **New: [Discord Phoenix support](#discord-phoenix).** Run Discord's native
> client on Linux or Apple silicon macOS, with optional Sunbird plugins.

## Quickstart

Start with an existing Home Manager, NixOS, or nix-darwin configuration.
For standalone Home Manager, merge this into `flake.nix`. Keep your existing
`home-manager` and `nixpkgs` inputs, configuration name, and system:

```nix
{
  inputs.nixcord.url = "github:4evy/nixcord";

  outputs =
    {
      home-manager,
      nixcord,
      nixpkgs,
      ...
    }:
    {
      homeConfigurations.alice = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        modules = [
          ./home.nix
          nixcord.homeModules.nixcord
        ];
      };
    };
}
```

For either system module, bind `nixcord` in the `outputs` arguments as above.
On NixOS, add `nixcord.nixosModules.nixcord` to the `nixosSystem` module list.
On nix-darwin, use this entry in the attribute set returned by `outputs`:

```nix
darwinConfigurations.my-mac = nix-darwin.lib.darwinSystem {
  modules = [
    ./configuration.nix
    nixcord.darwinModules.nixcord
  ];
};
```

Keep your existing Mac configuration name and `nixpkgs.hostPlatform`.

If you already run Home Manager inside NixOS or nix-darwin, keep its system
module and use Nixcord's Home Manager module instead. In your `modules` list
in `flake.nix`, replace `home-manager.users.alice = ./home.nix;` with:

```nix
{
  home-manager.users.alice.imports = [
    ./home.nix
    nixcord.homeModules.nixcord
  ];
}
```

### Enable Vencord plugins

Add these settings to `home.nix` or your system configuration on x86-64 Linux or
Apple silicon macOS. On ARM64 Linux, use the [Phoenix example](#discord-phoenix)
instead.

```nix
{
  nixpkgs.config.allowUnfreePackages = [ "discord" ];

  programs.nixcord = {
    enable = true;
    discord.vencord.enable = true;
    config.plugins = {
      hideMedia.enable = true;
      messageLinkEmbeds.enable = true;
      messageLatency = {
        enable = true;
        latency = 3; # Flag messages that took at least three seconds to send
      };
    };
  };
}
```

Home Manager gets the target user from `home.username`. If you imported
`nixosModules.nixcord` or `darwinModules.nixcord` directly, set
`programs.nixcord.user = "alice";` to the name of an existing local account.
On nix-darwin, this is separate from `system.primaryUser`.

With `home-manager.useGlobalPkgs = true`, put the unfree allowlist in the system
configuration, not `home.nix`. If the system sets `nixpkgs.pkgs` to an existing
package set, pass `config.allowUnfreePackages` to the Nixpkgs import instead.

Rebuild and reopen Discord. For Equicord, replace `discord.vencord.enable` with
`discord.equicord.enable`.

Hover over an attachment to use **Hide Media**, or paste a Discord message link
to see its preview. Find more plugin names and settings in the
[option reference].

## Discord Phoenix

Try Discord's native client without adding a module:

```sh
nix run github:4evy/nixcord#discord-phoenix
```

Phoenix is unpatched by default. To opt in to the standalone account access and
build expiry patches, run `nix run github:4evy/nixcord#discord-phoenix-patched`
or set `programs.nixcord.discord.phoenix.patch.enable = true;`.

To install Phoenix with plugins instead of the Electron client, use Sunbird:

```nix
{
  nixpkgs.config.allowUnfreePackages = [
    "discord-phoenix"
    # "insert-dylib" # Uncomment on macOS for Sunbird
  ];

  programs.nixcord = {
    enable = true;
    discord.enable = false;
    discord.phoenix.enable = true;
    discord.phoenix.sunbird.enable = true;
  };
}
```

Keep `programs.nixcord.user` for a system module. Phoenix supports x86-64 and
ARM64 Linux and Apple silicon macOS. Linux also has an optional FHS build.

**Want both clients?** On x86-64 Linux or Apple silicon macOS, keep the
Vencord or Equicord quickstart (including `"discord"` in the allowlist). Add
`"discord-phoenix"` to that list and `"insert-dylib"` on macOS. Add these two
lines inside the existing `programs.nixcord` block:

```nix
discord.phoenix.enable = true;
discord.phoenix.sunbird.enable = true;
```

Leave `discord.enable` on. This installs two apps: Electron Discord with your
chosen mod, and Phoenix with Sunbird. Within Phoenix itself, Sunbird replaces
the standalone patch; it does not install a second copy of Phoenix.

Rebuild, reopen Phoenix, and go to **User Settings -> Sunbird Settings ->
Plugin Catalog**. Install `call-timer` for elapsed time in voice calls and
`ctrl-enter-send` to make Enter insert a newline and Ctrl+Enter send. Restart
Phoenix for the call timer to appear.

To keep a JavaScript plugin in your Nix configuration, save Sunbird's
[show-me-your-name.js] next to your module and add this line inside the
`programs.nixcord` block above. If you use a Git-backed flake, track the file
in Git too:

```nix
discord.phoenix.sunbird.plugins.show-me-your-name = ./show-me-your-name.js;
```

Rebuild and reopen Phoenix to show usernames alongside display names. Phoenix
does not use Vencord's `config.plugins`. See the [Phoenix and Sunbird guide].

## Configuration

**Use Vesktop instead.** Replace the quickstart's `programs.nixcord` block
to switch clients and set a custom font with Quick CSS:

```nix
{
  programs.nixcord = {
    enable = true;
    discord.enable = false;
    vesktop.enable = true;

    config.useQuickCss = true;
    quickCss = "body { --font-primary: monospace; }";
  };
}
```

For a system module, keep `programs.nixcord.user`. To install both clients, keep
the quickstart settings and add `vesktop.enable = true`.

### What else can I configure?

- **Discord:** Run Stable, PTB, Canary, and Development side by side with
  `discord.branches`. Configure OpenASAR, Krisp, native preferences, and launch
  flags.
- **Other desktop clients:** Vesktop uses Vencord; Equibop uses Equicord.
  [GoofCord](https://4evy.github.io/nixcord/#sec-goofcord) and
  [Legcord](https://4evy.github.io/nixcord/#sec-legcord) support either mod.
  [Dorion](https://4evy.github.io/nixcord/#sec-dorion) needs a first login
  before Nixcord can apply Vencord settings.
- **Plugins and themes:** Set built-in plugin options, Quick CSS, and local or
  online themes. Add
  [third-party plugins](https://4evy.github.io/nixcord/#sec-user-plugins) with
  `userPlugins` and use `extraConfig` or client-specific overrides.
- **Browser extensions:**
  [Import settings](https://4evy.github.io/nixcord/#sec-browser) into Vencord or
  Equicord, or load a preconfigured unpacked Chromium extension.
- **Migrating settings:** Turn an existing Vencord or Equicord backup into Nix
  with the [settings converter](https://4evy.github.io/nixcord/#sec-converter).

See the [option reference] for all client, mod, and plugin options.

## Without flakes

From your configuration directory, pin Nixcord with `npins`. Skip `init` if you
already have an `npins` directory:

```sh
nix-shell -p npins --run 'npins init --bare'
nix-shell -p npins --run 'npins add github 4evy nixcord --branch main'
```

Import the pinned module in `home.nix` (adjust `./npins` if needed), then add
the quickstart's Discord settings, including the unfree allowlist:

```nix
let
  sources = import ./npins;
  nixcord = import sources.nixcord { };
in
{
  imports = [ nixcord.homeModules.nixcord ];
}
```

For a system module, use `nixcord.nixosModules.nixcord` or
`nixcord.darwinModules.nixcord` and set `programs.nixcord.user`. Keep `npins` in
version control and update the pin with `npins update nixcord`.

Other pinning tools can import the same [`default.nix`](default.nix). It also
exports standalone packages and an overlay under `pkgs.nixcord`.

---

[Contributing](https://4evy.github.io/nixcord/#contributing) · Build the manual
with `nix build .#docs` or its option data with `nix build .#docs-json`.

Vencord and Equicord violate Discord's terms of service. See the
[Vencord FAQ](https://vencord.dev/support/) before using them.

[option reference]: https://4evy.github.io/nixcord/#sec-options
[Phoenix and Sunbird guide]: https://4evy.github.io/nixcord/#sec-phoenix
[show-me-your-name.js]: https://assets.sunbird.tools/plugins/show-me-your-name.js
