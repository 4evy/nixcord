<script lang="ts">
import ChevronRight from '@lucide/svelte/icons/chevron-right';
import { focusClass } from '../classes';
import type { OptionSection } from '../types';
import OptionCategoryIcon from './OptionCategoryIcon.svelte';
import OptionDefinition from './OptionDefinition.svelte';
import PluginOptionGroup from './PluginOptionGroup.svelte';

let {
  filtering = false,
  onOptionToggle,
  onPluginToggle,
  onToggle,
  open = false,
  openOptionNames,
  openPluginNames,
  section,
}: {
  filtering?: boolean;
  onOptionToggle: (optionName: string, open: boolean) => void;
  onPluginToggle: (pluginName: string, open: boolean) => void;
  onToggle: (open: boolean) => void;
  open?: boolean;
  openOptionNames: Set<string>;
  openPluginNames: Set<string>;
  section: OptionSection;
} = $props();

const unit = $derived(section.category === 'sunbird' ? 'plugins' : 'options');
const countLabel = $derived(
  filtering && section.optionCount !== section.totalOptionCount
    ? `${section.optionCount.toLocaleString('en')} of ${section.totalOptionCount.toLocaleString('en')}`
    : section.totalOptionCount.toLocaleString('en')
);
</script>

<details
  id={section.id}
  class="group/section first:rounded-t-xl last:rounded-b-xl"
  {open}
  ontoggle={(event) => {
    // Ignore queued events from removed categories and controlled updates
    if (event.currentTarget.isConnected && event.currentTarget.open !== open) {
      onToggle(event.currentTarget.open);
    }
  }}
>
  <summary
    class={`flex cursor-pointer list-none items-center gap-2 rounded-[inherit] px-3 py-2.5 hover:bg-panel group-open/section:bg-panel @min-[36rem]:gap-4 @min-[36rem]:px-5 [&::-webkit-details-marker]:hidden ${focusClass}`}
  >
    <span class="flex size-10 shrink-0 items-center justify-center text-muted">
      <OptionCategoryIcon category={section.category} />
    </span>
    <h3 class="min-w-0 flex-1 text-[15px]/snug font-semibold @min-[46rem]:grid @min-[46rem]:grid-cols-[14rem_1fr] @min-[46rem]:items-center">
      {section.title}
      <span class="block text-sm/5 font-normal text-muted @max-[46rem]:sr-only">
        {section.description}
      </span>
    </h3>
    <data class="text-right text-[13px]/5 text-muted tabular-nums" value={section.optionCount}>
      {countLabel} <span class="@max-[28rem]:sr-only">{unit}</span>
    </data>
    <ChevronRight
      size={17}
      class="shrink-0 text-muted transition-transform group-open/section:rotate-90 motion-reduce:transition-none"
      aria-hidden="true"
    />
  </summary>

  {#if open}
    {#if section.optionCount === 0}
      <p
        class="my-4 rounded-r-sm border-l-4 border-neutral-300 bg-neutral-50 px-4 py-3 text-neutral-700 dark:border-neutral-600 dark:bg-[#171d24] dark:text-neutral-300"
      >
        No matching options in this category.
      </p>
    {:else}
      <ul
        class="list-none border-t border-line px-3 @min-[36rem]:px-5 [&>li:last-child>details]:border-0"
      >
        {#each section.items as item (item.kind === 'plugin' ? item.group.name : item.option.name)}
          {#if item.kind === 'plugin'}
            <PluginOptionGroup
              group={item.group}
              {filtering}
              open={openPluginNames.has(item.group.name)}
              {openOptionNames}
              onToggle={(isOpen) => onPluginToggle(item.group.name, isOpen)}
              {onOptionToggle}
            />
          {:else}
            <OptionDefinition
              option={item.option}
              name={item.option.name}
              open={openOptionNames.has(item.option.name)}
              onToggle={(isOpen) => onOptionToggle(item.option.name, isOpen)}
            />
          {/if}
        {/each}
      </ul>
    {/if}
  {/if}
</details>
