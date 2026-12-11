<script lang="ts">
import ArrowUpRight from '@lucide/svelte/icons/arrow-up-right';
import GitBranch from '@lucide/svelte/icons/git-branch';
import GitCommitHorizontal from '@lucide/svelte/icons/git-commit-horizontal';
import Menu from '@lucide/svelte/icons/menu';
import X from '@lucide/svelte/icons/x';
import { onMount } from 'svelte';
import { focusClass } from '../classes';
import { mainToc, revision } from '../content';
import ProjectLogo from './ProjectLogo.svelte';
import ModeToggle from './ModeToggle.svelte';

const sections = mainToc.flatMap((item) => [item, ...(item.children ?? [])]);
const linkClass = `flex items-center gap-3 rounded-lg px-3 py-2 text-sm 2xl:text-[15px] [@media(min-height:950px)]:py-2.5 font-medium text-muted hover:bg-panel hover:text-ink aria-[current=location]:bg-selected aria-[current=location]:text-accent ${focusClass}`;

let activeHref = $state('#nixcord-manual');
let menu: HTMLDialogElement;
let sidebar: HTMLElement;

onMount(() => {
  function updateActiveSection() {
    const atBottom =
      window.scrollY + window.innerHeight >= document.documentElement.scrollHeight - 2;
    const offset = window.innerWidth < 1024 ? 104 : 56;
    const current = sections.findLast((item) => {
      const section = document.getElementById(item.href.slice(1));
      if (!section) return false;
      const top = section.getBoundingClientRect().top;
      return top <= offset || (atBottom && item.href === location.hash && top < window.innerHeight);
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
    class={`inline-flex items-center gap-2 text-[21px] font-bold tracking-tight ${focusClass}`}
    href="#nixcord-manual"
    onclick={() => menu.close()}
  >
    <img src={`${import.meta.env.BASE_URL}nixcord-logo.svg`} alt="" width="34" height="34">
    Nixcord
    <span
      class="rounded-md border border-line bg-page px-1.5 py-0.5 text-xs font-medium tracking-normal text-muted"
      >Docs</span
    >
  </a>
{/snippet}

{#snippet navigation()}
  <nav aria-label="Manual sections" class="space-y-0.5 px-4 py-2">
    {#each sections as item (item.href)}
      <a
        class={item.icon
          ? linkClass
          : `mt-6 mb-2 block px-3 text-[11px] font-semibold tracking-widest text-muted uppercase hover:text-ink aria-[current=location]:text-accent ${focusClass}`}
        href={item.href}
        aria-current={activeHref === item.href ? 'location' : undefined}
        onclick={() => menu.close()}
      >
        {#if typeof item.icon === 'string'}
          <ProjectLogo project={item.icon} />
        {:else if item.icon}
          <item.icon class="shrink-0" size={18} aria-hidden="true" />
        {/if}
        {item.label}
        {#if item.href === '#sec-sunbird'}
          <span
            class="ml-auto rounded-md bg-orange-500/15 px-1.5 py-0.5 text-[11px] font-semibold text-orange-800 dark:text-orange-300"
            >New</span
          >
        {/if}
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
  <div class="flex items-center justify-between pt-5 pr-4 pb-4 pl-6">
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
  class="sticky top-0 z-40 flex h-16 items-center gap-1 border-b border-line bg-page px-3 lg:hidden"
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
  <div class="ml-auto"><ModeToggle /></div>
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
