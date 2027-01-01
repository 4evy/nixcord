<script lang="ts">
import cache from '../../../../nix/cache.conf?raw';
import { linkClass, paragraphClass, subheadingClass } from '../classes';
import CodeBlock from './CodeBlock.svelte';

// Keep both examples in sync with the cache used by the build
const settings = cache.trim().split('\n').map((line) => {
  const [name, value] = line.split(' = ');
  return `  ${name} = [\n    "${value}"\n  ];`;
});
const systemConfig = `nix.settings = {\n${settings.join('\n')}\n};`;
let system = $state(true);
</script>

<p class={paragraphClass}>
  A binary cache lets Nix download a package someone has already built.
  For example, Nix can fetch Vencord from Nixcord’s cache while it still
  downloads Discord from Discord’s servers and patches it locally. You can
  skip this entire step if you prefer to build the mods yourself.
</p>

<h4 class={subheadingClass}>1. Tell Nix where to look</h4>
<p class={paragraphClass}>
  The substituter is the cache URL. The public key lets Nix accept store
  paths signed by Nixcord. This trust applies to the whole Nix installation
  when you add the key system-wide. Only add it if you trust the publisher.
  The <code>extra-</code> prefix keeps your existing caches and keys.
</p>
<fieldset class="mt-4 flex flex-wrap gap-x-6 border-b border-line">
  <legend class="sr-only">Where do you configure Nix?</legend>
  {#each [true, false] as host}
    <label class="cursor-pointer border-b-2 border-transparent py-2 text-sm font-semibold text-muted has-checked:border-accent has-checked:text-accent has-focus-visible:outline-2">
      <input class="sr-only" type="radio" name="cache" value={host} bind:group={system}>
      {host ? 'NixOS or nix-darwin' : 'nix.conf'}
    </label>
  {/each}
</fieldset>
{#if system}
  <p class={paragraphClass}>
    Put this in your system configuration, even if you manage Discord with
    Home Manager or Hjem. Rebuild the system once. The new cache takes
    effect on subsequent builds.
  </p>
  <CodeBlock code={systemConfig} label="System configuration" wrap />
{:else}
  <p class={paragraphClass}>
    For single-user Nix, add these lines to <code>~/.config/nix/nix.conf</code>.
    For multi-user Nix, use <code>/etc/nix/nix.conf</code> or your installer’s
    custom configuration file and restart the Nix daemon.
  </p>
  <CodeBlock code={cache} language="ini" label="nix.conf" wrap />
{/if}

<h4 class={subheadingClass}>2. Match the package inputs</h4>
<p class={paragraphClass}>
  Nix needs an exact store path match. By default, Nixcord uses your
  system’s Nixpkgs. With a Nixcord flake module, put this setting beside
  <code>programs.nixcord.enable</code> and rebuild your configuration.
</p>
<CodeBlock code="programs.nixcord.useGlobalPkgs = false;" compact wrap />
<p class={paragraphClass}>
  This selects Nixcord’s pinned packages for the current platform. Other
  programs keep your usual Nixpkgs. Evaluating a second package set can
  take more time and memory. The
  <a class={linkClass} href="#without-flakes">non-flake modules</a>
  use the host package set in either case.
</p>

<h4 class={subheadingClass}>3. Check what Nix sees</h4>
<CodeBlock
  language="shell"
  label="Inspect Nix settings"
  code={'nix config show substituters\nnix config show trusted-public-keys'}
  wrap
/>
<p class={paragraphClass}>
  Look for the release URL and the <code>nixcord-1</code> key. If Nix
  ignores an untrusted substituter, check the daemon’s configuration.
  On a hit, the build log shows Nix copying a path from the cache.
  A package already in your store needs no download. A custom build,
  a different pin or a build that CI hasn’t published yet can still
  compile locally.
</p>
<a class={linkClass} href="#getting-started">Return to installation</a>
