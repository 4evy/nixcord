<script lang="ts">
import ChevronRight from '@lucide/svelte/icons/chevron-right';
import type { Snippet } from 'svelte';
import { introductionToc } from '../content';
import ProjectLogo from './ProjectLogo.svelte';

let { id, children }: { id: string; children: Snippet } = $props();
const item = $derived(introductionToc.find((link) => link.href === `#${id}`)!);
</script>

<details
  class="group/guide border-b border-line last:border-b-0"
  data-guide
  ontoggle={(event) => {
    // Let a link to this guide reopen it after a manual close
    if (!event.currentTarget.open && location.hash === item.href) {
      history.replaceState(history.state, '', location.pathname + location.search);
    }
  }}
>
  <summary
    {id}
    class="flex min-h-15 cursor-pointer list-none items-center gap-3 py-3 hover:text-accent group-open/guide:text-accent [&::-webkit-details-marker]:hidden"
  >
    <span class="grid size-7 shrink-0 place-items-center">
      {#if typeof item.icon === 'string'}
        <ProjectLogo project={item.icon} size={22} />
      {:else}
        <item.icon size={20} aria-hidden="true" />
      {/if}
    </span>
    <h3 class="flex-1 text-base/6 font-semibold tracking-tight group-open/guide:text-xl">
      {item.label}
    </h3>
    <ChevronRight class="mr-1 text-muted group-open/guide:rotate-90" size={18} aria-hidden="true" />
  </summary>
  <div class="pb-7 text-[15px]/[1.65] @min-[40rem]:pl-10 @min-[48rem]:text-base/7">
    {@render children()}
  </div>
</details>
