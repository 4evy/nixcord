<script lang="ts">
import { getPluginOptionLabel } from '../options';
import type { PluginOptionGroup } from '../types';
import OptionDefinition from './OptionDefinition.svelte';

let {
  filtering = false,
  group,
  onOptionToggle,
  onToggle,
  open = false,
  openOptionNames,
}: {
  filtering?: boolean;
  group: PluginOptionGroup;
  onOptionToggle: (optionName: string, open: boolean) => void;
  onToggle: (open: boolean) => void;
  open?: boolean;
  openOptionNames: Set<string>;
} = $props();

const enable = $derived(group.options.find((option) => option.name === `${group.name}.enable`));
const settings = $derived(group.options.filter((option) => option !== enable));
const countLabel = $derived(
  filtering && group.optionCount !== group.totalOptionCount
    ? `${group.optionCount} of ${group.totalOptionCount} options`
    : `${group.totalOptionCount} ${group.totalOptionCount === 1 ? 'option' : 'options'}`
);
</script>

<OptionDefinition
  name={group.name}
  label={group.name.split('.').at(-1)}
  description={group.description}
  badge={countLabel}
  option={enable}
  {open}
  {onToggle}
>
  {#if settings.length}
    <ul
      class="mt-2 list-none border-l-2 border-line pl-3 @min-[30rem]:pl-5 [&>li:last-child>details]:border-0"
    >
      {#each settings as option (option.name)}
        <OptionDefinition
          {option}
          name={option.name}
          label={getPluginOptionLabel(group.name, option.name)}
          open={openOptionNames.has(option.name)}
          onToggle={(isOpen) => onOptionToggle(option.name, isOpen)}
        />
      {/each}
    </ul>
  {/if}
</OptionDefinition>
