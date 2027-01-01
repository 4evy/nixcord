<script lang="ts">
import ArrowUpRight from '@lucide/svelte/icons/arrow-up-right';
import GitBranch from '@lucide/svelte/icons/git-branch';
import GitCommitHorizontal from '@lucide/svelte/icons/git-commit-horizontal';
import Menu from '@lucide/svelte/icons/menu';
import X from '@lucide/svelte/icons/x';
import { onMount } from 'svelte';
import { focusClass } from '../classes';
import { mainToc, revision } from '../content';
import GuideIcon from './GuideIcon.svelte';
import ModeToggle from './ModeToggle.svelte';

const sections = mainToc.flatMap((item) => [item, ...(item.children ?? [])]);
const linkClass = `flex min-h-10 items-center gap-3 border-l-2 border-transparent px-3 py-1 text-[14px]/5 text-muted hover:text-ink aria-[current=location]:border-accent aria-[current=location]:bg-selected aria-[current=location]:font-semibold aria-[current=location]:text-accent lg:min-h-8 [@media(min-height:950px)]:min-h-9 ${focusClass}`;

let activeHref = $state('#nixcord-manual');
let menu: HTMLDialogElement;
let sidebar: HTMLElement;

onMount(() => {
  function updateActiveSection() {
    const atBottom =
      window.scrollY + window.innerHeight >= document.documentElement.scrollHeight - 2;
    const offset = window.innerWidth < 1024 ? 104 : 56;
    // A link to a short final section can reach the bottom before its heading
    // reaches the reading position. Keep a direct jump to that section active
    const target = atBottom ? document.getElementById(location.hash.slice(1)) : null;
    const anchored = target && target.getBoundingClientRect().top > offset
      ? sections.find((item) => item.href === location.hash)
      : undefined;
    const current = anchored ?? sections.findLast((item) => {
      const section = document.getElementById(item.href.slice(1));
      if (!section) return false;
      const top = section.getBoundingClientRect().top;
      return atBottom ? top < window.innerHeight : top <= offset;
    });
    if (!current || activeHref === current.href) return;
    activeHref = current.href;
    requestAnimationFrame(() => {
      const link = sidebar.querySelector('[aria-current]');
      if (!link) return;
      const bounds = sidebar.getBoundingClientRect();
      const { top, bottom } = link.getBoundingClientRect();
      if (top < bounds.top) sidebar.scrollTop -= bounds.top - top + 8;
      if (bottom > bounds.bottom) sidebar.scrollTop += bottom - bounds.bottom + 8;
    });
  }

  updateActiveSection();
  window.addEventListener('scroll', updateActiveSection, { passive: true });
  window.addEventListener('hashchange', updateActiveSection);
  const observer = new ResizeObserver(updateActiveSection);
  observer.observe(document.getElementById('content') ?? document.body);
  observer.observe(document.documentElement);
  return () => {
    window.removeEventListener('scroll', updateActiveSection);
    window.removeEventListener('hashchange', updateActiveSection);
    observer.disconnect();
  };
});
</script>

{#snippet brand()}
  <a
    class={`inline-flex items-center gap-2 font-serif text-[23px] font-bold tracking-tighter italic ${focusClass}`}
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
          : `mt-4 mb-1 flex items-center gap-3 px-3 py-1 font-mono text-[11px] font-semibold tracking-widest text-accent after:h-px after:grow after:bg-line uppercase hover:text-ink aria-[current=location]:text-accent ${focusClass}`}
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
      class={`inline-flex items-center gap-2 text-sm font-medium hover:text-ink ${focusClass}`}
      href="https://redirect.github.com/4evy/nixcord"
      ><GitBranch size={16} aria-hidden="true" /> GitHub
      <ArrowUpRight size={14} aria-hidden="true" /></a
    >
    <a
      class={`inline-flex items-center gap-1 text-xs hover:text-accent ${focusClass}`}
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
  <div class="min-h-0 flex-1 overflow-y-auto overscroll-contain" bind:this={sidebar}>
    {@render navigation()}
  </div>
  {@render footer()}
</aside>

<header
  data-manual-nav
  class="sticky top-0 z-40 flex h-15 items-center gap-1 border-b border-line bg-sidebar px-3 lg:hidden"
>
  <button
    type="button"
    aria-label="Open navigation"
    aria-haspopup="dialog"
    class={`grid size-11 cursor-pointer place-items-center ${focusClass}`}
    onclick={() => menu.showModal()}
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
  class="m-0 h-dvh max-h-none w-72 max-w-full overscroll-contain bg-sidebar text-ink backdrop:bg-black/50"
>
  <div class="sticky top-0 flex items-center justify-between bg-sidebar py-3 pr-3 pl-6">
    {@render brand()}
    <button
      type="button"
      aria-label="Close navigation"
      class={`grid size-11 cursor-pointer place-items-center ${focusClass}`}
      onclick={() => menu.close()}
    >
      <X size={20} aria-hidden="true" />
    </button>
  </div>
  {@render navigation()}
  {@render footer()}
</dialog>
