<script lang="ts">
let { name }: { name: string } = $props();

const parts = $derived(name.split('.'));
</script>

<code class="font-mono text-sm/5 wrap-anywhere">
  {#each parts as part, index}
    {#if index === parts.length - 1}
      <span class="font-semibold text-ink">{part}</span>
    {:else}
      <span class="font-normal text-muted">{part}.</span><wbr>
    {/if}
  {/each}
</code>
