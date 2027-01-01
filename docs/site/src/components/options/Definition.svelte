<script lang="ts">
import ChevronRight from '@lucide/svelte/icons/chevron-right';
import Link from '@lucide/svelte/icons/link';
import type { Snippet } from 'svelte';
import { linkClass, literalCodeClass } from '../../classes';
import { guideForOption } from '../../content';
import { stringifyDocValue } from '../../options';
import type { OptionEntry } from '../../types';
import CodeBlock from '../CodeBlock.svelte';
import OptionName from './Name.svelte';

let {
  option,
  name,
  label = name,
  description = stringifyDocValue(option?.description),
  badge = option?.type,
  openNames,
  children,
}: {
  option: OptionEntry | undefined;
  name: string;
  label?: string;
  description?: string;
  badge?: string;
  openNames: Set<string>;
  children?: Snippet;
} = $props();

const open = $derived(openNames.has(name));
const guide = $derived(guideForOption(name));
const plugin = $derived(!!children);
const choices = $derived(!plugin && option?.type?.startsWith('one of '));
const badgeLabel = $derived(badge && (choices ? 'enum' : badge));
const optionId = $derived(`opt-${option?.name ?? name}`);
</script>

{#snippet valueRow(title: string, value: string, lines = value.split('\n').length)}
  <div class={['flex min-w-0 flex-wrap items-baseline gap-2', lines > 1 && 'w-full']}>
    <dt class="text-muted">{title}</dt>
    <dd class={['min-w-0', lines > 1 && 'w-full']}>
      {#if lines > 12}
        <details>
          <summary class="cursor-pointer py-2 font-medium text-accent">
            Full value ({lines} lines)
          </summary>
          <CodeBlock code={value} label={`${label} ${title.toLowerCase()}`} compact wrap />
        </details>
      {:else if lines > 1}
        <CodeBlock code={value} label={`${label} ${title.toLowerCase()}`} compact wrap />
      {:else}
        <code class={literalCodeClass}>{value}</code>
      {/if}
    </dd>
  </div>
{/snippet}

<li>
  <details
    id={`opt-${name}`}
    class="border-b border-line target:bg-selected/50 has-[>summary:target]:bg-selected/50"
    bind:open={() => open, (value) => {
      if (value) openNames.add(name);
      else openNames.delete(name);
    }}
  >
    <summary
      id={name !== option?.name && option ? optionId : undefined}
      class="grid cursor-pointer list-none grid-cols-[auto_minmax(0,1fr)] items-start gap-x-3 gap-y-1 rounded-md py-3.5 hover:bg-panel @min-[30rem]:grid-cols-[auto_minmax(0,1fr)_auto] [&::-webkit-details-marker]:hidden"
    >
      <ChevronRight
        size={16}
        class={`mt-0.5 text-muted transition-transform motion-reduce:transition-none ${open ? 'rotate-90' : ''}`}
        aria-hidden="true"
      />
      {#if option?.sunbird}<span class="sr-only">Plugin ID: </span>{/if}
      <OptionName name={label} />
      {#if description}
        <span
          class={[
            'col-start-2 text-sm/5 -col-end-1 text-muted wrap-anywhere @min-[80rem]:text-[15px]/6',
            open ? 'whitespace-pre-line' : 'line-clamp-2',
          ]}
        >
          {#each description.split(/`([^`]+)`/) as part, index}
            {#if index % 2}<code class="text-[0.94em] text-ink">{part}</code>{:else}{part}{/if}
          {/each}
        </span>
      {/if}
      {#if badgeLabel}
        <span
          class="col-start-2 max-w-full justify-self-start rounded-md bg-panel px-2 py-0.5 text-xs/5 text-muted wrap-anywhere @min-[30rem]:col-start-3 @min-[30rem]:row-start-1 @min-[30rem]:max-w-[35cqi] @min-[30rem]:justify-self-end"
        >
          {#if option?.sunbird?.badge}<span class="sr-only">Platforms: </span>{/if}
          {badgeLabel}
        </span>
      {/if}
    </summary>
    {#if open}
      <div class="pb-4 text-sm @min-[30rem]:pl-7">
        {#if option}
          {#if plugin}
            {#if name.includes('<name>')}
              <p class="mb-2 wrap-anywhere">
                Replace <code>&lt;name&gt;</code> in <code>{option.name}</code>
                with your custom plugin’s ID.
              </p>
            {:else}
              <CodeBlock code={`${option.name} = true;`} {label} compact wrap />
            {/if}
            {#if option.sunbird}
              <p class="mt-3 text-muted wrap-anywhere">{stringifyDocValue(option.description)}</p>
            {/if}
          {/if}

          <div class="flex flex-wrap items-center justify-between gap-x-6 gap-y-2 pt-2">
            <dl class="flex min-w-0 flex-wrap gap-x-6 gap-y-2 text-[13px]">
              {#if option.sunbird}
                {#if !option.sunbird.badge}
                  <div class="flex items-baseline gap-2">
                    <dt class="text-muted">Platforms</dt>
                    <dd>Linux, macOS</dd>
                  </div>
                {/if}
                <div class="flex flex-wrap items-baseline gap-2">
                  <dt class="text-muted">Bundle</dt>
                  <dd>{option.sunbird.bundle}</dd>
                </div>
              {/if}
              {#if (plugin || choices) && option.type}
                <div class="flex min-w-0 flex-wrap items-baseline gap-2 wrap-anywhere">
                  <dt class="text-muted">{choices ? 'Values' : 'Type'}</dt>
                  <dd>{option.type}</dd>
                </div>
              {/if}
              {#if option.default != null}
                {@render valueRow('Default', stringifyDocValue(option.default))}
              {/if}
              {#if !plugin && option.example != null}
                {@render valueRow('Example', stringifyDocValue(option.example))}
              {/if}
              {#if option.declarations?.length}
                <div class="flex min-w-0 flex-wrap items-baseline gap-2 wrap-anywhere">
                  <dt class="text-muted">Declared by</dt>
                  {#each option.declarations as declaration}
                    <dd><a class={linkClass} href={declaration.url}>{declaration.name}</a></dd>
                  {/each}
                </div>
              {/if}
            </dl>
            <div class="flex flex-wrap gap-x-4 text-[13px]">
              <a class={`inline-flex min-h-9 items-center ${linkClass}`} href={guide.href}>
                {guide.label} guide
              </a>
              <a
                class={`inline-flex min-h-9 items-center gap-1.5 ${linkClass}`}
                href={`#${optionId}`}
              >
                <Link size={14} aria-hidden="true" />
                Link to this {plugin ? 'plugin' : 'option'}
              </a>
            </div>
          </div>
        {/if}
        {@render children?.()}
      </div>
    {/if}
  </details>
</li>
