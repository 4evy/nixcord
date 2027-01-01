<script lang="ts">
import ArrowRight from '@lucide/svelte/icons/arrow-right';
import CodeBlock from './CodeBlock.svelte';

const examples = [
  {
    label: 'Sunbird',
    setup: 'Phoenix with Sunbird',
    guide: '#sec-sunbird',
    feature: 'Call timer',
    settings: `discord.phoenix.enable = true;
  discord.phoenix.clientMod = "sunbird";
  config.plugins.sunbird.call-timer.enable = true;`,
  },
  {
    label: 'Vesktop',
    setup: 'Vesktop with Vencord',
    guide: '#sec-vesktop',
    feature: 'HideMedia',
    settings: `vesktop.enable = true;
  config.plugins.hideMedia.enable = true;`,
  },
  {
    label: 'Equicord',
    setup: 'Equicord on Electron',
    guide: '#sec-configuration',
    feature: 'Call timer',
    settings: `discord.electron.enable = true;
  discord.electron.clientMod = "equicord";
  config.plugins.callTimer.enable = true;`,
  },
  {
    label: 'Browser',
    setup: 'the browser extension',
    guide: '#sec-browser',
    feature: 'HideMedia',
    settings: `browser.enable = true;
  browser.client = "vencord";
  config.plugins.hideMedia.enable = true;`,
  },
];
let selected = $state(examples[0]!);
const code = $derived(`programs.nixcord = {
  enable = true;
  ${selected.settings}
};`);
</script>

<header
  id="nixcord-manual"
  class="grid items-center gap-8 pb-8 @min-[44rem]:grid-cols-[1fr_1.2fr] @min-[55rem]:gap-14"
>
  <div>
    <h1 class="wordmark">Nixcord</h1>
    <p class="mt-5 text-base/6 text-pretty @min-[54rem]:text-lg/7">
      Configure Discord clients, plugins and themes in Nix. Use Home
      Manager, Hjem, NixOS or <span class="whitespace-nowrap">nix-darwin</span>.
    </p>
    <nav class="mt-6 flex flex-wrap items-center gap-x-3 gap-y-2 text-[13px] font-semibold @min-[21rem]:gap-x-5 @min-[21rem]:text-sm" aria-label="Quick links">
      <a class="install inline-flex min-h-11 items-center gap-2 rounded-sm px-3 @min-[21rem]:gap-3 @min-[21rem]:px-4" href="#getting-started">
        Install Nixcord <ArrowRight size={17} aria-hidden="true" />
      </a>
      <a class="text-accent underline underline-offset-4 hover:decoration-2" href="#sec-converter">
        Convert settings
      </a>
    </nav>
  </div>

  <div class="sample min-w-0 overflow-hidden rounded-md border border-line bg-panel">
    <fieldset class="flex border-b border-line">
      <legend class="sr-only">Example client</legend>
      {#each examples as example}
        <label class="flex min-h-11 flex-1 cursor-pointer items-center justify-center border-r border-line text-xs @min-[25rem]:text-sm font-semibold text-muted last:border-r-0 hover:text-ink has-checked:bg-accent has-checked:text-on-accent has-focus-visible:outline-2 has-focus-visible:-outline-offset-4">
          <input type="radio" class="sr-only" name="client" value={example} bind:group={selected}>
          {example.label}
          {#if example.guide === '#sec-sunbird'}
            <span class="hidden @min-[61rem]:inline">&nbsp;(Phoenix)</span>
          {/if}
        </label>
      {/each}
    </fieldset>
    <div aria-live="polite">
      <CodeBlock {code} label={selected.feature} wrap />
    </div>
    <a class="flex items-center justify-between border-t border-line px-4 py-2 text-sm font-medium text-accent hover:underline focus-visible:-outline-offset-4" href={selected.guide}>
      Set up {selected.setup}
      <ArrowRight size={15} aria-hidden="true" />
    </a>
  </div>
</header>

<style>
.wordmark {
  font: bold italic min(20cqi, 5rem)/1.08 Georgia, serif;
  letter-spacing: .015em;
  padding-inline-start: .055em;
  color: light-dark(var(--color-accent), var(--color-ink));
  text-shadow:
    .014em .014em var(--color-page),
    .03em .03em light-dark(#a9b2ff, var(--color-brand));
}
@container (min-width: 44rem) {
  .wordmark { font-size: min(9.25cqi, 7rem); }
}
.install {
  background: var(--color-brand);
  color: white;
  box-shadow: 0 3px 0 #3641bc;
}
.install:hover { transform: translateY(-1px); }
.install:active { transform: translateY(2px); box-shadow: none; }
.sample { box-shadow: 4px 4px var(--color-line); }
.sample :global(figure) {
  display: flex;
  flex-direction: column-reverse;
  border: none;
  border-radius: 0;
  margin: 0;
}
.sample :global(figcaption) { border: none; }
.sample :global(pre) {
  padding: 1rem clamp(.5rem, 3cqi, 1rem) 0;
  min-height: 10rem;
  font-size: clamp(.75rem, 1.48cqi, .9rem);
}
</style>
