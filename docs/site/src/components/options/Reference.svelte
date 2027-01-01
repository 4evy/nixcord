<script lang="ts">
import { onMount, tick, untrack } from 'svelte';
import { SvelteSet } from 'svelte/reactivity';
import { focusClass, paragraphClass } from '../../classes';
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
let optionsLoading = $state(false);
let optionsError = $state('');
let query = $state(initialSearchState.query);
let category = $state<OptionCategoryFilter>(initialSearchState.category);
let openCategory = $state<OptionCategory | null>(null);
const openPluginNames = new SvelteSet<string>();
const openOptionNames = new SvelteSet<string>();
let referenceElement = $state<HTMLElement | null>(null);
let loadPromise: Promise<void> | null = null;

const sections = $derived(filterAndGroupOptions(options, { category, query }));
const guides = $derived(searchGuides(query));
const isFiltering = $derived(query.trim().length > 0);
const totalMatches = $derived(sections.reduce((total, section) => total + section.optionCount, 0));
const totalOptions = $derived(
  category === 'all'
    ? options.length
    : options.filter((option) => option.category === category).length
);

$effect(() => {
  if (typeof window === 'undefined') return;

  const nextSearch = serializeOptionSearchState(window.location.search, { category, query });
  if (nextSearch === window.location.search) return;

  window.history.replaceState(
    window.history.state,
    '',
    `${window.location.pathname}${nextSearch}${window.location.hash}`
  );
});

$effect(() => {
  if (!optionsLoaded) return;

  if (category !== 'all') {
    openCategory = category;
    return;
  }

  // Only reset disclosures when the filters change
  const current = untrack(() => openCategory);
  const currentSection = sections.find((section) => section.category === current);
  if (currentSection && (!isFiltering || currentSection.optionCount > 0)) return;

  openCategory = isFiltering
    ? (sections.find((section) => section.optionCount > 0)?.category ?? null)
    : null;
});

onMount(() => {
  window.addEventListener('hashchange', handleHashChange);
  window.addEventListener('popstate', handlePopState);

  const shouldLoadImmediately =
    isReferenceHash(window.location.hash) || query.trim().length > 0 || category !== 'all';
  let observer: IntersectionObserver | null = null;

  if (shouldLoadImmediately) {
    void ensureOptionsLoaded();
  } else if ('IntersectionObserver' in window && referenceElement) {
    observer = new IntersectionObserver(
      (entries) => {
        if (!entries.some((entry) => entry.isIntersecting)) return;
        observer?.disconnect();
        void ensureOptionsLoaded();
      },
      { rootMargin: '1000px 0px' }
    );
    observer.observe(referenceElement);
  } else {
    void ensureOptionsLoaded();
  }

  return () => {
    observer?.disconnect();
    window.removeEventListener('hashchange', handleHashChange);
    window.removeEventListener('popstate', handlePopState);
  };
});

function ensureOptionsLoaded(): Promise<void> {
  if (optionsLoaded) return Promise.resolve();
  if (loadPromise) return loadPromise;

  optionsLoading = true;
  optionsError = '';
  loadPromise = loadOptions()
    .then(async (loadedOptions) => {
      options = loadedOptions;
      optionsLoaded = true;
      optionsLoading = false;
      await tick();
      await revealCurrentHash();
    })
    .catch((error: unknown) => {
      optionsError = error instanceof Error ? error.message : 'Could not load options.json';
      optionsLoading = false;
      loadPromise = null;
    });

  return loadPromise;
}

function handleHashChange() {
  if (!isReferenceHash(window.location.hash)) return;
  void ensureOptionsLoaded().then(revealCurrentHash);
}

function handlePopState() {
  const nextState = parseOptionSearchState(window.location.search);
  query = nextState.query;
  category = nextState.category;

  if (isReferenceHash(window.location.hash) || query || category !== 'all') {
    void ensureOptionsLoaded().then(revealCurrentHash);
  }
}

async function revealCurrentHash() {
  if (!optionsLoaded || typeof window === 'undefined') return;

  const hash = window.location.hash;
  const categoryTarget = categoryFromSectionHash(hash);

  if (categoryTarget) {
    category = categoryTarget;
    openCategory = categoryTarget;
    await scrollToHashTarget(hash);
    return;
  }

  const optionTarget = resolveOptionHashTarget(options, hash);
  if (optionTarget) {
    category = optionTarget.category;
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

    if (optionTarget.pluginName) openPluginNames.add(optionTarget.pluginName);
    if (optionTarget.optionName) openOptionNames.add(optionTarget.optionName);

    await scrollToHashTarget(hash);
    return;
  }

  if (hash === '#sec-options') await scrollToHashTarget(hash);
}

async function scrollToHashTarget(hash: string) {
  await tick();
  await nextAnimationFrame();
  const target = await waitForHashTarget(decodeURIComponent(hash.slice(1)));
  if (!target) return;

  await waitForStableLayout(target);
  alignHashTarget(target);
  await nextAnimationFrame();
  alignHashTarget(target);
}

async function waitForHashTarget(id: string): Promise<HTMLElement | null> {
  for (let attempt = 0; attempt < 20; attempt += 1) {
    const target = document.getElementById(id);
    if (target) return target;
    await new Promise((resolve) => setTimeout(resolve, 25));
  }

  return null;
}

async function waitForStableLayout(target: HTMLElement): Promise<void> {
  let previousTargetTop = -1;
  let previousBodyHeight = -1;
  let stableChecks = 0;

  for (let attempt = 0; attempt < 20; attempt += 1) {
    await new Promise((resolve) => setTimeout(resolve, 50));
    const targetTop = Math.round(target.getBoundingClientRect().top + window.scrollY);
    const bodyHeight = document.body.scrollHeight;

    if (targetTop === previousTargetTop && bodyHeight === previousBodyHeight) stableChecks += 1;
    else stableChecks = 0;

    if (stableChecks >= 2) return;
    previousTargetTop = targetTop;
    previousBodyHeight = bodyHeight;
  }
}

function nextAnimationFrame(): Promise<void> {
  return new Promise((resolve) => requestAnimationFrame(() => resolve()));
}

function alignHashTarget(target: HTMLElement | null) {
  if (!target) return;

  const stickyNavHeight =
    window.innerWidth < 1024
      ? (document.querySelector<HTMLElement>('[data-manual-nav]')?.getBoundingClientRect().height ??
        0)
      : 16;
  const targetTop = target.getBoundingClientRect().top + window.scrollY;
  window.scrollTo({ top: Math.max(0, targetTop - stickyNavHeight - 16) });
}

function handleSectionToggle(sectionCategory: OptionCategory, isOpen: boolean) {
  if (isOpen) openCategory = sectionCategory;
  else if (openCategory === sectionCategory) openCategory = null;
}

function handlePluginToggle(pluginName: string, isOpen: boolean) {
  if (isOpen) openPluginNames.add(pluginName);
  else openPluginNames.delete(pluginName);
}

function handleOptionToggle(optionName: string, isOpen: boolean) {
  if (isOpen) openOptionNames.add(optionName);
  else openOptionNames.delete(optionName);
}

function isReferenceHash(hash: string): boolean {
  return hash === '#sec-options' || hash.startsWith('#options-') || hash.startsWith('#opt-');
}
</script>

<section bind:this={referenceElement} class="mt-3 border-t-2 border-line pt-7" aria-labelledby="sec-options">
  <header class="flex flex-wrap items-center gap-x-3 gap-y-1">
    <h2
      id="sec-options"
      class="text-[22px]/tight @min-[26rem]:text-[26px]/tight font-semibold tracking-tight"
    >
      Option reference
    </h2>
    {#if optionsLoaded}
      <span class="mx-1 grow self-end border-b-2 border-dotted border-line mb-1.5"></span>
      <p
        class="font-mono text-[13px] text-muted"
        role="status"
      >
        {#if guides.length}
          {guides.length} {guides.length === 1 ? 'guide' : 'guides'} ·
        {/if}
        {#if isFiltering}
          {totalMatches.toLocaleString('en')} of
        {/if}
        {totalOptions.toLocaleString('en')}
        <span class="@max-[26rem]:sr-only">options</span>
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

    {#if optionsError}
      <div
        class="my-3 rounded-r-sm border-l-4 border-[#ff6700] bg-orange-50 px-4 py-3 text-neutral-950 dark:bg-[#2a1d18] dark:text-neutral-100"
        role="alert"
      >
        <p class="m-0">Could not load the option reference: {optionsError}</p>
        <button
          type="button"
          class={`mt-3 rounded-sm border border-neutral-300 bg-white px-3 py-1.5 text-sm font-semibold text-neutral-900 shadow-sm hover:bg-neutral-50 dark:border-neutral-700 dark:bg-[#12171d] dark:text-neutral-100 dark:hover:bg-[#171d24] ${focusClass}`}
          onclick={() => void ensureOptionsLoaded()}
        >
          Retry
        </button>
      </div>
    {:else if optionsLoading || !optionsLoaded}
      <p class={paragraphClass} role="status">Loading configuration options…</p>
    {:else}
      <OptionsToolbar bind:query bind:category />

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
        <div class="my-5 rounded-lg bg-panel p-6 text-sm">
          <p role="status">
            {#if category === 'sunbird'}
              No Sunbird plugins match “{query}”.
            {:else}
              No options match “{query}”{category === 'all' ? '.' : ' in this category.'}
            {/if}
          </p>
          <p class="mt-2 text-muted">Try a plugin name or a shorter search.</p>
          <button
            class={`mt-2 min-h-11 cursor-pointer text-accent underline underline-offset-3 ${focusClass}`}
            type="button"
            onclick={() => {
              query = '';
              if (category !== 'sunbird') category = 'all';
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
                open={openCategory === section.category}
                {openPluginNames}
                {openOptionNames}
                onToggle={(isOpen) => handleSectionToggle(section.category, isOpen)}
                onPluginToggle={handlePluginToggle}
                onOptionToggle={handleOptionToggle}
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
