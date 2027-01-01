<script lang="ts">
import { exampleClass, linkClass, literalCodeClass, paragraphClass } from '../classes';
import {
  darwinExample,
  flakeExample,
  hjemExample,
  homeManagerExample,
  nixosExample,
} from '../content';
import darwinPinned from '../examples/without-flakes/darwin.nix?raw';
import hjemPinned from '../examples/without-flakes/hjem.nix?raw';
import homeManagerPinned from '../examples/without-flakes/home-manager.nix?raw';
import nixosPinned from '../examples/without-flakes/nixos.nix?raw';
import CodeBlock from './CodeBlock.svelte';

let {
  selectedSetup = $bindable(),
  withoutFlakes = false,
}: {
  selectedSetup: string;
  withoutFlakes?: boolean;
} = $props();

const nixos = { label: 'NixOS', command: 'sudo nixos-rebuild switch' };
const darwin = { label: 'nix-darwin', command: 'sudo darwin-rebuild switch' };

const setups = [
  {
    id: 'home-manager',
    label: 'Home Manager',
    argument: 'extraSpecialArgs',
    code: homeManagerExample,
    pinned: homeManagerPinned,
    file: 'home.nix',
    commands: [{ label: 'Terminal', command: 'home-manager switch' }],
  },
  {
    id: 'hjem',
    label: 'Hjem',
    argument: 'specialArgs',
    code: hjemExample,
    pinned: hjemPinned,
    file: 'configuration.nix',
    commands: [nixos, darwin],
  },
  {
    id: 'nixos',
    label: 'NixOS',
    argument: 'specialArgs',
    code: nixosExample,
    pinned: nixosPinned,
    file: 'configuration.nix',
    commands: [nixos],
  },
  {
    id: 'darwin',
    label: 'nix-darwin',
    argument: 'specialArgs',
    code: darwinExample,
    pinned: darwinPinned,
    file: 'darwin-configuration.nix',
    commands: [darwin],
  },
];

const setup = $derived(setups.find((item) => item.id === selectedSetup) ?? setups[0]!);

const stepClass = `${exampleClass} relative [counter-increment:step] before:absolute before:grid before:size-7 before:place-items-center before:rounded-full before:bg-selected before:text-sm before:font-semibold before:text-accent before:content-[counter(step)] [&_h4]:min-h-7 [&_h4]:pl-10`;
</script>

<p class="mb-4 text-sm/6 text-muted">
  {#if withoutFlakes}
    Pin Nixcord with <code>npins</code> and import it in your configuration.
    You can also <a class={linkClass} href="#binary-cache">enable the binary cache</a>.
  {:else}
    Choose your setup or
    <a class={linkClass} href="#without-flakes">install without flakes</a>.
  {/if}
</p>

<fieldset class="mb-7 min-w-0">
  <legend class="sr-only">Choose your setup</legend>
  <div class="grid grid-cols-2 border-b border-line @min-[19rem]:flex @min-[19rem]:gap-x-4 @min-[26rem]:gap-x-7">
    {#each setups as item (item.id)}
      <label
        class="-mb-px flex min-h-11 cursor-pointer items-center border-b-2 border-transparent text-[13px] font-semibold text-muted hover:text-ink has-checked:border-accent has-checked:text-accent has-focus-visible:outline-2 has-focus-visible:outline-accent @min-[26rem]:text-sm"
      >
        <input
          class="sr-only"
          type="radio"
          name={withoutFlakes ? 'pinned-setup' : 'installation-setup'}
          value={item.id}
          bind:group={selectedSetup}
        >
        <span>{item.label}</span>
      </label>
    {/each}
  </div>
</fieldset>

<ol class="space-y-7 [counter-reset:step]">
  <li class={stepClass}>
    {#if withoutFlakes}
      <div>
        <h4 class="font-semibold">Pin Nixcord</h4>
        <p class={paragraphClass}>
          Run these commands in your configuration directory.
          Skip initialization if <code>npins/</code> already exists.
        </p>
        <p class={paragraphClass}>
          Commit the <code>npins/</code> directory with your configuration
          so every rebuild uses the same revision.
        </p>
      </div>
      <div class="min-w-0 [&>figure:first-child]:mt-0">
        <CodeBlock
          code="nix-shell -p npins --run 'npins init --bare'"
          label="Initialize once"
          language="shell"
          wrap
        />
        <CodeBlock
          code="nix-shell -p npins --run 'npins add github 4evy nixcord --branch main'"
          label="Add Nixcord"
          language="shell"
          wrap
        />
      </div>
    {:else}
      <div>
        <h4 class="font-semibold">Add Nixcord to your flake</h4>
        <p class={paragraphClass}>
          Add <code class={literalCodeClass}>nixcord.url</code> to your existing
          <code class={literalCodeClass}>inputs</code>.
        </p>
        <p class={paragraphClass}>
          To download prebuilt mods instead of compiling them, set up the
          <a class={linkClass} href="#binary-cache">binary cache</a>.
        </p>
      </div>
      <CodeBlock code={flakeExample} label="flake.nix" wrap />
    {/if}
  </li>
  <li class={stepClass}>
    <div>
      <h4 class="font-semibold">Import the {setup.label} module</h4>
      {#if withoutFlakes}
        <p class={paragraphClass}>
          Merge this example into <code>{setup.file}</code>. Adjust
          <code>./npins</code> relative to that file. If it starts with
          module arguments, put <code>let</code> after them.
        </p>
      {:else}
        <p class={paragraphClass}>
          Name your flake inputs with <code>{'outputs = inputs@{ ... }:'}</code>.
          Pass them to the {setup.label} configuration in <code>flake.nix</code>.
        </p>
        <CodeBlock code={`${setup.argument} = { inherit inputs; };`} compact wrap />
      {/if}
      {#if selectedSetup === 'home-manager'}
        <p class="my-3 text-sm/6 text-muted">
          Home Manager supplies your username and home directory.
        </p>
        {#if !withoutFlakes}
          <details class="mt-4 text-sm/6">
            <summary class="cursor-pointer font-medium text-accent">
              Home Manager inside NixOS or nix-darwin
            </summary>
            <p class={paragraphClass}>
              Use <code>home-manager.extraSpecialArgs</code> for the inputs.
              You can also import the module directly in <code>flake.nix</code>
              and skip the inputs and import in <code>home.nix</code>. Replace
              <code>alice</code> with your username.
            </p>
            <CodeBlock
              code={'home-manager.users.alice.imports = [\n  ./home.nix\n  inputs.nixcord.homeModules.nixcord\n];'}
              compact
              wrap
            />
          </details>
        {/if}
      {:else if selectedSetup === 'hjem'}
        <p class={paragraphClass}>
          Keep your existing Hjem import on NixOS or nix-darwin. Replace
          <code>your-username</code> with your Hjem user. Keep Hjem’s default
          linker for writable settings files. Put client settings under
          <code>hjem.users.your-username.programs.nixcord</code> and keep
          the package allowlist in the host configuration.
        </p>
        <p class={paragraphClass}>
          If <code>hjemModules</code> is missing, choose a Nixcord revision
          with Hjem support.
        </p>
      {:else}
        <p class={paragraphClass}>
          Replace <code>your-username</code> with an existing local account.
          {#if selectedSetup === 'darwin'}
            Set <code>programs.nixcord.user</code> even if you already set
            <code>system.primaryUser</code>.
          {/if}
        </p>
      {/if}
      <p class={paragraphClass}>
        This installs Discord Electron with Vencord on x86-64 Linux or
        Apple silicon macOS. Nixcord warns if you enable it without
        selecting a client or the browser extension.
        On ARM64 Linux, use the
        <a class={linkClass} href="#sec-phoenix">Phoenix settings</a>.
        For web only, use the
        <a class={linkClass} href="#sec-browser">browser settings</a>.
        Keep the module import in either case. For the call timer on
        the front page, use the
        <a class={linkClass} href="#sec-sunbird">Sunbird example</a>
        including its package allowlist.
      </p>
      <details class="mt-4 text-sm/6">
        <summary class="cursor-pointer font-medium text-accent">Where to allow unfree packages</summary>
        <p class={paragraphClass}>
          Allow <code>discord</code> where you configure Nixpkgs.
          {#if selectedSetup === 'home-manager'}
            With <code>home-manager.useGlobalPkgs = true</code>, move the
            allowlist to the host configuration.
          {/if}
          If you set <code>nixpkgs.pkgs</code>, pass
          <code>config.allowUnfreePackages</code> to the Nixpkgs import.
        </p>
      </details>
    </div>
    <CodeBlock code={withoutFlakes ? setup.pinned : setup.code} label={setup.file} wrap />
  </li>
  <li class={stepClass}>
    <div>
      <h4 class="font-semibold">Apply your configuration</h4>
      <p class={paragraphClass}>
        {#if selectedSetup === 'hjem'}
          Run the command for your system.
        {:else if selectedSetup === 'home-manager'}
          For standalone Home Manager, use the command shown. If your
          system manages Home Manager, rebuild the host instead.
        {/if}
        {#if !withoutFlakes}Include your usual flake path or host name.{/if}
        Quit Discord completely, including its tray icon, before rebuilding.
        Reopen it when the switch finishes.
        With the Electron example, hover over a message containing an image.
        HideMedia adds a button to hide the attachment.
      </p>
    </div>
    <div class="[&>figure:first-child]:mt-0">
      {#each setup.commands as { label, command } (command)}
        <CodeBlock code={command} language="shell" {label} wrap />
      {/each}
    </div>
  </li>
</ol>
{#if withoutFlakes}
  <details class="mt-6 border-y border-line py-3">
    <summary class="cursor-pointer font-medium text-accent">Update the pin</summary>
    <p class={paragraphClass}>
      Run this in the same directory, rebuild, and commit the updated
      <code>npins/sources.json</code>.
    </p>
    <CodeBlock code="nix-shell -p npins --run 'npins update nixcord'" language="shell" compact wrap />
  </details>
  <details class="border-b border-line py-3">
    <summary class="cursor-pointer font-medium text-accent">
      Other pinning tools, packages, and overlays
    </summary>
    <p class={paragraphClass}>
      Import the pinned source’s <code>default.nix</code> with
      <code>nixcord = import pathToSource {'{ }'};</code>. Keep the module
      and settings from the example.
    </p>
    <p class={paragraphClass}>
      Access standalone packages through <code>nixcord.packages</code>.
      Add <code>nixcord.overlays.default</code> to your Nixpkgs overlays
      to expose them under <code>pkgs.nixcord</code>.
    </p>
  </details>
{:else}
  <details class="mt-6 border-y border-line py-3">
    <summary class="cursor-pointer font-medium text-accent">Update Nixcord</summary>
    <p class={paragraphClass}>
      From the directory containing <code>flake.nix</code>, update the
      Nixcord input. Use your input’s name if you renamed it. Rebuild
      with the same switch command and restart the client. Keep the
      updated <code>flake.lock</code> with your configuration.
    </p>
    <CodeBlock code="nix flake update nixcord" language="shell" compact wrap />
  </details>
{/if}
<div class="mt-4 flex flex-wrap gap-x-6 text-sm font-medium">
  <a class={linkClass} href="#sec-configuration">Add plugins and themes</a>
  <a class={linkClass} href="#sec-converter">Convert existing settings</a>
</div>
