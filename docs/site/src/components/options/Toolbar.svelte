<script lang="ts">
import Search from '@lucide/svelte/icons/search';
import X from '@lucide/svelte/icons/x';
import { focusClass } from '../../classes';
import type { OptionCategoryFilter } from '../../types';
import OptionCategoryIcon from './CategoryIcon.svelte';

let {
  category = $bindable(),
  query = $bindable(),
}: {
  category: OptionCategoryFilter;
  query: string;
} = $props();

const categories: { label: string; value: OptionCategoryFilter }[] = [
  { label: 'All', value: 'all' },
  { label: 'Clients & config', value: 'core' },
  { label: 'Shared plugins', value: 'shared' },
  { label: 'Vencord', value: 'vencord' },
  { label: 'Equicord', value: 'equicord' },
  { label: 'Moonlight', value: 'moonlight' },
  { label: 'Sunbird', value: 'sunbird' },
  { label: 'Equicord Phoenix', value: 'equicord-phoenix' },
];

let search: HTMLInputElement;
const shortcut = /Mac|iPhone|iPad/.test(navigator.platform) ? '⌘ K' : 'Ctrl K';
const examples = $derived(
  category === 'sunbird'
    ? ['voice call', 'themes', 'registry']
    : category === 'equicord-phoenix'
      ? ['callTimer', 'format', 'showSeconds']
      : category === 'moonlight'
        ? ['callTimer', 'betterCodeblocks', 'lineNumbers']
        : ['hideMedia', 'binary cache']
);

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
        ? 'Plugin ID, setting, feature or platform…'
        : 'Search options, plugins and guides…'}
      autocomplete="off"
      bind:this={search}
      bind:value={query}
    >
    {#if query}
      <button
        type="button"
        class={`grid size-8 cursor-pointer place-items-center rounded hover:bg-selected hover:text-ink ${focusClass}`}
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
        {#each examples as example}
          <button
            class={`min-h-9 cursor-pointer font-mono text-accent underline-offset-3 hover:underline ${focusClass}`}
            type="button"
            aria-label={`Search for ${example}`}
            onclick={() => (query = example)}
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
    <fieldset class="mt-3 grid min-w-0 grid-cols-3 gap-1 @min-[45rem]:flex @min-[45rem]:flex-wrap">
      <legend class="sr-only">Category</legend>
      {#each categories as item (item.value)}
        <label
          class={[item.value === 'equicord-phoenix' && 'col-span-2', 'relative inline-flex min-h-10 cursor-pointer items-center justify-center gap-1 rounded-sm px-1 text-xs @min-[28rem]:px-3 @min-[28rem]:text-sm @min-[28rem]:gap-2 font-medium text-muted hover:bg-panel hover:text-ink has-checked:bg-selected has-checked:text-accent has-focus-visible:outline-2 has-focus-visible:outline-offset-2 has-focus-visible:outline-accent']}
        >
          <input
            class="sr-only"
            type="radio"
            name="options-category"
            aria-label={item.label}
            value={item.value}
            bind:group={category}
          >
          {#if item.value !== 'all'}
            <OptionCategoryIcon category={item.value} compact />
          {/if}
          {#if item.value === 'core' || item.value === 'shared'}
            <span class="@min-[33rem]:hidden">{item.value === 'core' ? 'Clients' : 'Shared'}</span>
            <span class="hidden @min-[33rem]:inline">{item.label}</span>
          {:else}
            {item.label}
          {/if}
        </label>
      {/each}
    </fieldset>
  {/if}
</search>
