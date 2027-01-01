<script lang="ts">
import Search from '@lucide/svelte/icons/search';
import X from '@lucide/svelte/icons/x';
import { optionCategoryOrder, type OptionCategoryFilter } from '../../types';
import OptionCategoryIcon from './CategoryIcon.svelte';

let {
  category = $bindable(),
  query = $bindable(),
}: {
  category: OptionCategoryFilter;
  query: string;
} = $props();

const categories = ['all', ...optionCategoryOrder] as const;
const filters = {
  all: { label: 'All', examples: ['hideMedia', 'binary cache'] },
  core: { label: 'Clients & config', examples: ['quickCss', 'browser'] },
  shared: { label: 'Shared plugins', examples: ['hideMedia', 'autoDnd'] },
  vencord: { label: 'Vencord', examples: ['editUsers', 'oneko'] },
  equicord: { label: 'Equicord', examples: ['callTimer', 'alwaysTrust'] },
  moonlight: { label: 'Moonlight', examples: ['callTimer', 'betterCodeblocks'] },
  sunbird: { label: 'Sunbird', examples: ['voice call', 'registry'] },
  'equicord-phoenix': { label: 'Equicord Phoenix', examples: ['callTimer', 'showSeconds'] },
} satisfies Record<OptionCategoryFilter, { label: string; examples: string[] }>;

let search: HTMLInputElement;
const shortcut = /Mac|iPhone|iPad/.test(navigator.platform) ? '⌘ K' : 'Ctrl K';

function focusSearch(event: KeyboardEvent) {
  if (!(event.metaKey || event.ctrlKey) || event.key.toLowerCase() !== 'k') return;
  if (event.altKey || event.shiftKey || document.querySelector('dialog[open]')) return;
  event.preventDefault();
  if (window.location.hash !== '#sec-options') {
    window.history.pushState(window.history.state, '', '#sec-options');
  }
  search.focus({ preventScroll: true });
  search.select();
  document.getElementById('sec-options')?.scrollIntoView();
}
</script>

<svelte:window onkeydown={focusSearch} />

<search aria-label="Configuration options" class="my-5">
  <label for="option-search" class="sr-only">
    {category === 'sunbird'
      ? 'Search Sunbird plugins by ID, setting, feature or platform'
      : 'Search configuration options and guides'}
  </label>
  <div
    class="flex h-12 items-center gap-3 rounded-md border border-line bg-panel shadow-[0_2px_0_var(--color-line)] px-4 text-muted focus-within:border-accent focus-within:ring-2 focus-within:ring-accent/20"
  >
    <Search size={19} class="shrink-0" aria-hidden="true" />
    <input
      class="h-full min-w-0 flex-1 text-base text-ink outline-none placeholder:text-muted sm:text-sm [&::-webkit-search-cancel-button]:appearance-none"
      id="option-search"
      type="search"
      aria-keyshortcuts="Meta+k Control+k"
      placeholder={category === 'sunbird'
        ? 'Search Sunbird plugins…'
        : 'Find options or guides…'}
      autocomplete="off"
      bind:this={search}
      bind:value={query}
    >
    {#if query}
      <button
        type="button"
        class="grid size-8 cursor-pointer place-items-center rounded hover:bg-selected hover:text-ink"
        aria-label="Clear option search"
        title="Clear search"
        onclick={() => {
          query = '';
          search.focus();
        }}
      >
        <X size={16} aria-hidden="true" />
      </button>
    {:else}
      <div class="hidden items-center gap-3 text-xs @min-[44rem]:flex">
        <span>Try</span>
        {#each filters[category].examples as example}
          <button
            class="min-h-9 cursor-pointer font-mono text-accent underline-offset-3 hover:underline"
            type="button"
            aria-label={`Search for ${example}`}
            onclick={() => {
              query = example;
              search.focus({ preventScroll: true });
            }}
          >
            {example}
          </button>
        {/each}
      </div>
      <kbd
        class="hidden rounded-md border border-line bg-page px-2 py-0.5 font-sans text-xs sm:block"
        aria-hidden="true"
        >{shortcut}</kbd
      >
    {/if}
  </div>

  {#if query || category !== 'all'}
    <fieldset class="mt-3 grid min-w-0 grid-cols-3 gap-1 @min-[40rem]:grid-cols-4 @min-[66rem]:flex">
      <legend class="sr-only">Category</legend>
      {#each categories as item (item)}
        <label
          class={[item === 'equicord-phoenix' && 'col-span-2 @min-[40rem]:col-span-1', 'relative inline-flex min-h-10 cursor-pointer items-center justify-center gap-1 rounded-sm px-1 text-xs @min-[30rem]:text-sm @min-[30rem]:gap-2 @min-[66rem]:px-3 font-medium text-muted hover:bg-panel hover:text-ink has-checked:bg-selected has-checked:text-accent has-focus-visible:outline-2 has-focus-visible:outline-offset-2 has-focus-visible:outline-accent']}
        >
          <input
            class="sr-only"
            type="radio"
            name="options-category"
            aria-label={filters[item].label}
            value={item}
            bind:group={category}
          >
          {#if item !== 'all'}
            <OptionCategoryIcon category={item} compact />
          {/if}
          {#if item === 'core' || item === 'shared'}
            <span class="@min-[43rem]:hidden">{item === 'core' ? 'Clients' : 'Shared'}</span>
            <span class="hidden @min-[43rem]:inline">{filters[item].label}</span>
          {:else}
            {filters[item].label}
          {/if}
        </label>
      {/each}
    </fieldset>
  {/if}
</search>
