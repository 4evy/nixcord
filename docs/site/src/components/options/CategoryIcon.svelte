<script lang="ts">
import Moon from '@lucide/svelte/icons/moon';
import Settings2 from '@lucide/svelte/icons/settings-2';
import type { OptionCategory } from '../../types';
import ProjectLogo from '../ProjectLogo.svelte';

let { category, compact = false }: { category: OptionCategory; compact?: boolean } = $props();
</script>

{#if category === 'core'}
  <Settings2 size={compact ? 17 : 26} class="shrink-0" aria-hidden="true" />
{:else if category === 'moonlight'}
  <Moon size={compact ? 17 : 26} class="shrink-0" aria-hidden="true" />
{:else if category === 'shared'}
  <span class="inline-flex shrink-0 items-center">
    <ProjectLogo project="vencord" size={compact ? 14 : 20} />
    <ProjectLogo project="equicord" size={compact ? 14 : 20} />
  </span>
{:else}
  <ProjectLogo
    project={category === 'equicord-phoenix' ? 'equicord' : category}
    size={compact ? 18 : category === 'sunbird' ? 38 : 28}
  />
{/if}
