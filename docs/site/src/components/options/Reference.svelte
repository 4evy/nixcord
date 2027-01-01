<script lang="ts">
import { tick, untrack } from 'svelte';
import { SvelteSet } from 'svelte/reactivity';
import { paragraphClass } from '../../classes';
import { searchGuides } from '../../content';
import {
  categoryFromSectionHash,
  filterAndGroupOptions,
  getPluginRoot,
  loadOptions,
  matchesOptionQuery,
  parseOptionSearchState,
  resolveOptionHashTarget,
  serializeOptionSearchState,
} from '../../options';
import type {
  OptionCategory,
  OptionCategoryFilter,
  OptionEntry,
  OptionReferenceSearchState,
} from '../../types';
import OptionSection from './Section.svelte';
import OptionsToolbar from './Toolbar.svelte';

const initialSearchState =
  typeof window === 'undefined'
    ? ({ category: 'all', query: '' } satisfies OptionReferenceSearchState)
    : parseOptionSearchState(window.location.search);

let options = $state.raw<OptionEntry[]>([]);
let optionsLoaded = $state(false);
let loading = false;
let optionsError = $state('');
let query = $state(initialSearchState.query);
let category = $state<OptionCategoryFilter>(initialSearchState.category);
let openCategory = $state<OptionCategory | null>(null);
const openNames = new SvelteSet<string>();

const sections = $derived(filterAndGroupOptions(options, { category, query }));
const guides = $derived(searchGuides(query));
const isFiltering = $derived(query.trim().length > 0);
const totalMatches = $derived(sections.reduce((total, section) => total + section.optionCount, 0));
const totalOptions = $derived(sections.reduce((sum, section) => sum + section.totalOptionCount, 0));

function changeSearch(nextQuery: string, nextCategory: OptionCategoryFilter, hash = '#sec-options') {
  query = nextQuery;
  category = nextCategory;
  const nextSearch = serializeOptionSearchState(window.location.search, { category, query });

  if (nextSearch !== location.search || hash !== location.hash) {
    history.replaceState(history.state, '', `${location.pathname}${nextSearch}${hash}`);
  }
}

$effect(() => {
  if (!optionsLoaded) return;

  if (category !== 'all') {
    openCategory = category;
    return;
  }

  if (!isFiltering) {
    openCategory = null;
    return;
  }

  // Prefer an exact plugin name over mentions in other settings
  const term = query.trim().toLowerCase();
  const exact = sections.find((section) =>
    section.items.some((item) =>
      item.kind === 'plugin' && item.group.name.split('.').at(-1)?.toLowerCase() === term
    )
  );
  if (exact) {
    openCategory = exact.category;
    return;
  }

  const current = untrack(() => openCategory);
  const currentSection = sections.find((section) => section.category === current);
  if (currentSection?.optionCount) return;
  openCategory = sections.find((section) => section.optionCount > 0)?.category ?? null;
});

function loadWhenVisible(node: HTMLElement) {
  if (
    isReferenceHash(location.hash) ||
    initialSearchState.query ||
    initialSearchState.category !== 'all' ||
    !('IntersectionObserver' in window)
  ) {
    void untrack(ensureOptionsLoaded);
    return;
  }

  const observer = new IntersectionObserver(
    (entries) => {
      if (!entries.some((entry) => entry.isIntersecting)) return;
      observer.disconnect();
      void ensureOptionsLoaded();
    },
    { rootMargin: '1000px 0px' }
  );
  observer.observe(node);
  return () => observer.disconnect();
}

async function ensureOptionsLoaded() {
  if (loading) return;
  if (!optionsLoaded) {
    loading = true;
    optionsError = '';
    try {
      options = await loadOptions();
      optionsLoaded = true;
    } catch (error) {
      optionsError = error instanceof Error ? error.message : 'Could not load options.json';
      return;
    } finally {
      loading = false;
    }
  }
  await revealCurrentHash();
}

function restoreSearch() {
  ({ query, category } = parseOptionSearchState(location.search));
  if (isReferenceHash(location.hash) || query || category !== 'all') void ensureOptionsLoaded();
}

async function revealCurrentHash() {
  const hash = location.hash;
  const categoryTarget = categoryFromSectionHash(hash);

  if (categoryTarget) {
    changeSearch('', categoryTarget, hash);
    openCategory = categoryTarget;
    await scrollToHashTarget(hash);
    return;
  }

  const optionTarget = resolveOptionHashTarget(options, hash);
  if (optionTarget) {
    openCategory = optionTarget.category;

    if (query && optionTarget.optionName) {
      const targetOption = options.find((option) => option.name === optionTarget.optionName);
      if (targetOption && !matchesOptionQuery(targetOption, query)) query = '';
    } else if (query && optionTarget.pluginName) {
      const pluginHasMatch = options.some(
        (option) =>
          getPluginRoot(option.name) === optionTarget.pluginName &&
          matchesOptionQuery(option, query)
      );
      if (!pluginHasMatch) query = '';
    }

    changeSearch(query, optionTarget.category, hash);
    if (optionTarget.pluginName) openNames.add(optionTarget.pluginName);
    if (optionTarget.optionName) openNames.add(optionTarget.optionName);

    await scrollToHashTarget(hash);
    return;
  }

  if (hash === '#sec-options') await scrollToHashTarget(hash);
}

async function scrollToHashTarget(hash: string) {
  await tick();
  if (window.location.hash !== hash) return;
  document.getElementById(decodeURIComponent(hash.slice(1)))?.scrollIntoView({ behavior: 'instant' });
}

function handleSectionToggle(sectionCategory: OptionCategory, isOpen: boolean) {
  if (isOpen) openCategory = sectionCategory;
  else if (openCategory === sectionCategory) openCategory = null;
}

function isReferenceHash(hash: string): boolean {
  return hash === '#sec-options' || hash.startsWith('#options-') || hash.startsWith('#opt-');
}
</script>

<svelte:window onhashchange={restoreSearch} onpopstate={restoreSearch} />

<section {@attach loadWhenVisible} class="mt-3 border-t-2 border-line pt-7" aria-labelledby="sec-options">
  <header class="flex flex-wrap items-center gap-x-3 gap-y-1">
    <h2 id="sec-options">Option reference</h2>
    {#if optionsLoaded}
      <span class="mx-1 mb-1.5 hidden grow self-end border-b-2 border-dotted border-line @min-[31rem]:block"></span>
      <p
        class="w-full font-mono text-[13px] text-muted @min-[31rem]:w-auto"
        role="status"
      >
        {#if guides.length}
          {guides.length} {guides.length === 1 ? 'guide' : 'guides'} ·
        {/if}
        {#if isFiltering}
          {totalMatches.toLocaleString('en')} of
        {/if}
        {totalOptions.toLocaleString('en')}
        options
      </p>
    {/if}
  </header>

  <section
    id="appendix-configuration-options"
    class="scroll-mt-20"
    aria-labelledby="appendix-configuration-options-heading"
  >
    <h3 id="appendix-configuration-options-heading" class="sr-only">
      Configuration options reference
    </h3>

    <OptionsToolbar
      bind:query={() => query, (value) => changeSearch(value, category)}
      bind:category={() => category, (value) => changeSearch(query, value)}
    />

    {#if optionsError}
      <div
        class="my-3 rounded-r-sm border-l-4 border-[#ff6700] bg-orange-50 px-4 py-3 text-neutral-950 dark:bg-[#2a1d18] dark:text-neutral-100"
        role="alert"
      >
        <p class="m-0">Could not load the option reference: {optionsError}</p>
        <button
          type="button"
          class="mt-3 rounded-sm border border-neutral-300 bg-white px-3 py-1.5 text-sm font-semibold text-neutral-900 shadow-sm hover:bg-neutral-50 dark:border-neutral-700 dark:bg-[#12171d] dark:text-neutral-100 dark:hover:bg-[#171d24]"
          onclick={() => void ensureOptionsLoaded()}
        >
          Retry
        </button>
      </div>
    {:else if !optionsLoaded}
      <p class={paragraphClass} role="status">Loading configuration options…</p>
    {:else}
      {#if guides.length}
        <nav class="mb-5 text-sm" aria-label="Matching guides">
          <h4 class="mb-1 font-mono text-xs uppercase tracking-widest text-muted">Guides</h4>
          {#each guides as guide (guide.href)}
            <a class="grid gap-x-4 py-2 hover:underline @min-[42rem]:grid-cols-[13rem_1fr]" href={guide.href}>
              <span class="font-semibold text-accent">{guide.label} →</span>
              <span class="text-muted">{guide.description}</span>
            </a>
          {/each}
        </nav>
      {/if}

      {#if isFiltering && totalMatches === 0 && !guides.length}
        <div class="my-5 rounded-lg bg-panel p-6 text-sm wrap-anywhere">
          <p role="status">
            {#if category === 'sunbird'}
              No Sunbird plugins match “{query}”.
            {:else}
              No options match “{query}”{category === 'all' ? '.' : ' in this category.'}
            {/if}
          </p>
          <p class="mt-2 text-muted">Try a plugin name or a shorter search.</p>
          <button
            class="mt-2 min-h-11 cursor-pointer text-accent underline underline-offset-3"
            type="button"
            onclick={() => {
              changeSearch('', category === 'sunbird' ? 'sunbird' : 'all');
              document.getElementById('option-search')?.focus();
            }}
          >
            {category === 'sunbird' ? 'Show all Sunbird plugins' : 'Clear search and filters'}
          </button>
        </div>
      {:else if totalMatches > 0}
        <div
          class="divide-y divide-line overflow-clip border-y border-line [&>details>summary]:focus-visible:-outline-offset-3"
        >
          {#each sections as section (section.id)}
            {#if !isFiltering || section.optionCount > 0}
              <OptionSection
                {section}
                filtering={isFiltering}
                {openNames}
                bind:open={
                  () => openCategory === section.category,
                  (value) => handleSectionToggle(section.category, value)
                }
              />
            {/if}
          {/each}
        </div>
      {/if}
    {/if}
  </section>
  <p class="mt-4 text-xs text-muted">
    Generated from the Nixcord modules and upstream plugin sources.
  </p>
</section>
