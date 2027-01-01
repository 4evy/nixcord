<script lang="ts">
import type { introductionToc } from '../content';
import ProjectLogo from './ProjectLogo.svelte';

let { icon: Icon, compact = false }: {
  icon: (typeof introductionToc)[number]['icon'];
  compact?: boolean;
} = $props();
</script>

<span class={['grid shrink-0 place-items-center', compact ? 'size-5' : 'size-7']} aria-hidden="true">
  {#if Icon === 'vesktop-equibop'}
    <span class="col-start-1 row-start-1 place-self-start">
      <ProjectLogo project="vesktop" size={compact ? 15 : 20} />
    </span>
    <span class="col-start-1 row-start-1 place-self-end">
      <ProjectLogo project="equibop" size={compact ? 15 : 20} />
    </span>
  {:else if typeof Icon === 'string'}
    <ProjectLogo project={Icon} size={compact ? 20 : 24} />
  {:else}
    <Icon size={compact ? 16 : 20} />
  {/if}
</span>
