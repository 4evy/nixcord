<script lang="ts">
import ChevronRight from '@lucide/svelte/icons/chevron-right';
import type { Snippet } from 'svelte';
import { introductionToc } from '../content';
import GuideIcon from './GuideIcon.svelte';

let { id, children }: { id: string; children: Snippet } = $props();
const item = $derived(introductionToc.find((link) => link.href === `#${id}`)!);
</script>

<details
  class="group/guide border-b border-line last:border-b-0 open:pb-3"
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
    <GuideIcon icon={item.icon} />
    <div class="min-w-0 flex-1 @min-[49rem]:grid @min-[49rem]:grid-cols-[14rem_1fr] @min-[49rem]:items-center">
      <h3 class="text-base/6 font-semibold tracking-tight group-open/guide:col-span-full group-open/guide:font-serif group-open/guide:text-2xl">
        {item.label}
      </h3>
      <span class="block text-sm/5 text-muted group-open/guide:hidden">
        {item.description}
      </span>
    </div>
    <ChevronRight class="mr-1 text-muted group-open/guide:rotate-90" size={18} aria-hidden="true" />
  </summary>
  <div class="pb-7 text-[15px]/[1.65] @min-[40rem]:pl-10 @min-[48rem]:text-base/7">
    {@render children()}
  </div>
</details>
