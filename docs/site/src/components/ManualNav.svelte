<script lang="ts">
import ArrowUpRight from '@lucide/svelte/icons/arrow-up-right';
import GitBranch from '@lucide/svelte/icons/git-branch';
import GitCommitHorizontal from '@lucide/svelte/icons/git-commit-horizontal';
import Menu from '@lucide/svelte/icons/menu';
import X from '@lucide/svelte/icons/x';
import { MediaQuery } from 'svelte/reactivity';
import { innerHeight, scrollY } from 'svelte/reactivity/window';
import { mainToc, revision } from '../content';
import GuideIcon from './GuideIcon.svelte';
import ModeToggle from './ModeToggle.svelte';

const sections = mainToc.flatMap((item) => [item, ...(item.children ?? [])]);
const linkClass = `flex min-h-10 items-center gap-3 border-l-2 border-transparent px-3 py-1 text-[14px]/5 text-muted hover:text-ink aria-[current=location]:border-accent aria-[current=location]:bg-selected aria-[current=location]:font-semibold aria-[current=location]:text-accent lg:min-h-8 [@media(min-height:950px)]:min-h-9`;

let { pageHeight }: { pageHeight: number } = $props();
const desktop = new MediaQuery('min-width: 64rem');
let hash = $state(globalThis.location?.hash ?? '');
let menu: HTMLDialogElement;
let sidebar: HTMLElement;

function showCurrentLink(container: HTMLElement) {
  container.querySelector('[aria-current]')?.scrollIntoView({
    block: 'nearest',
    behavior: 'instant',
  });
}

const activeHref = $derived.by(() => {
  const height = innerHeight.current ?? 0;
  const atBottom = (scrollY.current ?? 0) + height >= pageHeight - 2;
  const offset = desktop.current ? 56 : 104;

  // Keep the linked heading active when the page ends before it reaches the top
  const target = atBottom && document.getElementById(hash.slice(1));
  if (target && target.getBoundingClientRect().top > offset) {
    const anchored = sections.find((item) => item.href === hash);
    if (anchored) return anchored.href;
  }

  return sections.findLast((item) => {
    const section = document.getElementById(item.href.slice(1));
    if (!section) return false;
    const top = section.getBoundingClientRect().top;
    return atBottom ? top < height : top <= offset;
  })?.href ?? '#nixcord-manual';
});

$effect(() => {
  // Keep the current link visible after navigation or a viewport resize
  activeHref;
  innerHeight.current;
  if (desktop.current) {
    menu.close();
    showCurrentLink(sidebar);
  } else if (menu.open) {
    showCurrentLink(menu);
  }
});
</script>

<svelte:window onhashchange={() => (hash = location.hash)} />

{#snippet brand()}
  <a
    class="inline-flex items-center gap-2 font-serif text-[23px] font-bold tracking-tighter italic"
    href="#nixcord-manual"
    onclick={() => menu.close()}
  >
    <img src={`${import.meta.env.BASE_URL}nixcord-logo.svg`} alt="" width="30" height="30">
    Nixcord
    <span class="font-mono text-[11px] font-medium tracking-widest text-muted uppercase not-italic">Manual</span>
  </a>
{/snippet}

{#snippet navigation()}
  <nav aria-label="Manual sections" class="px-3 py-2">
    {#each sections as item (item.href)}
      <a
        class={item.icon
          ? linkClass
          : `mt-4 mb-1 flex items-center gap-3 border-l-2 border-transparent px-3 py-1 font-mono text-[11px] font-semibold tracking-widest text-accent after:h-px after:grow after:bg-line uppercase hover:text-ink aria-[current=location]:border-accent aria-[current=location]:bg-selected`}
        href={item.href}
        aria-current={activeHref === item.href ? 'location' : undefined}
        onclick={() => menu.close()}
      >
        {#if item.icon}
          <GuideIcon icon={item.icon} compact />
        {/if}
        {item.label}
      </a>
    {/each}
  </nav>
{/snippet}

{#snippet footer()}
  <footer class="flex items-center justify-between border-t border-line px-6 py-4 text-muted">
    <a
      class="inline-flex items-center gap-2 text-sm font-medium hover:text-ink"
      href="https://redirect.github.com/4evy/nixcord"
      ><GitBranch size={16} aria-hidden="true" /> GitHub
      <ArrowUpRight size={14} aria-hidden="true" /></a
    >
    <a
      class="inline-flex items-center gap-1 text-xs hover:text-accent"
      href={`https://redirect.github.com/4evy/nixcord/commit/${revision}`}
      title={`Revision ${revision}`}
    >
      <GitCommitHorizontal size={15} aria-hidden="true" />
      <code>{revision.slice(0, 8)}</code>
    </a>
  </footer>
{/snippet}

<aside class="sticky top-0 hidden h-dvh flex-col border-r border-line bg-sidebar lg:flex">
  <div class="flex items-center justify-between border-b border-line py-3 pr-3 pl-5">
    {@render brand()}
    <ModeToggle />
  </div>
  <div class="min-h-0 flex-1 overflow-y-auto overscroll-contain scroll-py-2" bind:this={sidebar}>
    {@render navigation()}
  </div>
  {@render footer()}
</aside>

<header
  class="sticky top-0 z-40 flex h-15 items-center gap-1 border-b border-line bg-sidebar px-3 lg:hidden"
>
  <button
    type="button"
    aria-label="Open navigation"
    aria-haspopup="dialog"
    class="grid size-11 cursor-pointer place-items-center"
    onclick={() => {
      menu.showModal();
      showCurrentLink(menu);
    }}
  >
    <Menu size={21} aria-hidden="true" />
  </button>
  {@render brand()}
  <nav aria-label="Shortcuts" class="ml-auto hidden items-center gap-5 pr-3 text-sm font-medium text-muted sm:flex">
    <a class="hover:text-accent" href="#sec-options">Options</a>
    <a class="hover:text-accent" href="#getting-started">Install</a>
    <a class="hover:text-accent" href="#binary-cache">Binary cache</a>
    <a class="hover:text-accent" href="#sec-clients">Clients</a>
  </nav>
  <div class="max-sm:ml-auto"><ModeToggle /></div>
</header>

<dialog
  bind:this={menu}
  closedby="any"
  aria-label="Documentation navigation"
  class="m-0 h-dvh max-h-none w-72 max-w-full overflow-y-auto overscroll-contain scroll-pt-19 scroll-pb-2 bg-sidebar text-ink backdrop:bg-black/50"
>
  <div class="sticky top-0 z-10 flex items-center justify-between border-b border-line bg-sidebar py-3 pr-3 pl-6">
    {@render brand()}
    <button
      type="button"
      aria-label="Close navigation"
      class="grid size-11 cursor-pointer place-items-center"
      onclick={() => menu.close()}
    >
      <X size={20} aria-hidden="true" />
    </button>
  </div>
  {@render navigation()}
  {@render footer()}
</dialog>
