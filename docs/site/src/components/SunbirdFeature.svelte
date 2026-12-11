<script lang="ts">
import ArrowRight from '@lucide/svelte/icons/arrow-right';
import ChevronDown from '@lucide/svelte/icons/chevron-down';
import ProjectLogo from './ProjectLogo.svelte';
import { linkClass } from '../classes';
import setup from '../examples/sunbird.nix?raw';
import { sunbirdPluginCount, sunbirdPluginPrefix } from '../options';
import CodeBlock from './CodeBlock.svelte';

const pluginLink =
  'font-medium text-ink underline decoration-muted/60 underline-offset-3 hover:text-accent hover:decoration-accent';
let expanded = $state(false);
</script>

<section
  id="sec-sunbird"
  aria-labelledby="sunbird-title"
  class="rounded-xl border border-orange-200/75 bg-orange-50/60 px-3 py-2 dark:border-orange-300/15 dark:bg-orange-300/5 @min-[40rem]:px-5 @min-[40rem]:py-3"
>
  <div class="flex flex-wrap items-center justify-between gap-x-4 gap-y-1">
    <div class="flex items-center gap-2 @max-[22rem]:[&_img]:w-6">
      <ProjectLogo project="sunbird" size={34} />
      <h2 id="sunbird-title" class="text-[14px]/5 font-semibold tracking-tight @min-[25rem]:text-base">
        Sunbird for <span class="whitespace-nowrap">Discord Phoenix</span>
      </h2>
      <span class="rounded-md @max-[20rem]:hidden bg-orange-500/15 px-1.5 py-0.5 text-[11px]/4 font-semibold text-orange-800 dark:text-orange-300">
        New
      </span>
    </div>
    <div class="flex flex-wrap items-center gap-x-5 text-[13px] font-semibold @min-[44rem]:text-sm @max-[22rem]:gap-x-3 @max-[22rem]:text-xs @max-[22rem]:[&_a_svg]:hidden">
      <button
        type="button"
        aria-expanded={expanded}
        aria-controls="sunbird-setup"
        class="group inline-flex min-h-10 cursor-pointer items-center gap-1.5 text-ink underline-offset-4 hover:underline"
        onclick={() => (expanded = !expanded)}
      >
        {expanded ? 'Hide setup' : 'Set up Sunbird'}
        <ChevronDown size={15} class="group-aria-expanded:rotate-180" aria-hidden="true" />
      </button>
      <a
        class="inline-flex min-h-10 items-center gap-1.5 text-ink underline-offset-4 hover:underline"
        href="?category=sunbird#sec-options"
      >
        <span class="@max-[22rem]:hidden">Browse</span> {sunbirdPluginCount} plugins <ArrowRight size={15} aria-hidden="true" />
      </a>
    </div>
  </div>

  <div
    id="sunbird-setup"
    hidden={!expanded}
    class="mt-3 border-t border-orange-300/30 pt-4 text-sm/6 @min-[58rem]:grid-cols-[minmax(0,1fr)_minmax(0,1.3fr)] @min-[58rem]:gap-8 @min-[58rem]:[&:not([hidden])]:grid"
  >
    <div class="max-w-[72ch] space-y-4">
      <p>
        Switch from Electron to Phoenix with a
        <a class={pluginLink} href={`#opt-${sunbirdPluginPrefix}.call-timer.enable`}>call timer</a>
        and <a class={pluginLink} href={`#opt-${sunbirdPluginPrefix}.ctrl-enter-send.enable`}>Ctrl+Enter to send</a>.
        You can also add <a class={pluginLink} href={`#opt-${sunbirdPluginPrefix}.desktop-themes.enable`}>custom themes</a>.
      </p>
      <ol class="list-decimal space-y-3 pl-5 marker:font-semibold">
        <li>
          <a href="#getting-started" class={linkClass}>Import Nixcord</a> and
          replace your Discord settings with this example.
        </li>
        <li>
          Keep <code>programs.nixcord.user</code> for system modules.
          On macOS, uncomment <code>"insert-dylib"</code>.
        </li>
        <li>
          Rebuild, reopen Phoenix, then check
          <strong>User Settings → Sunbird Settings</strong>.
        </li>
      </ol>
      <div class="mt-2 flex flex-wrap items-center gap-x-5 font-medium">
        <a class={`inline-block py-2 ${linkClass}`} href="#sec-converter"
          >Convert <code>plugins.json</code> to Nix</a
        >
        <a class={`inline-block py-2 ${linkClass}`} href="#sec-phoenix">Read the Phoenix guide</a>
      </div>
    </div>
    {#if expanded}
      <div class="min-w-0 [&_figure]:bg-page [&_figure]:mb-0 @min-[58rem]:[&_figure]:mt-0">
        <CodeBlock code={setup} label="Sunbird" wrap />
      </div>
    {/if}
  </div>
</section>
