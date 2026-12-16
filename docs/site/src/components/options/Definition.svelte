<script lang="ts">
import ChevronRight from '@lucide/svelte/icons/chevron-right';
import Link from '@lucide/svelte/icons/link';
import type { Snippet } from 'svelte';
import { focusClass, linkClass, literalCodeClass } from '../../classes';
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
  onToggle,
  open = false,
  children,
}: {
  option: OptionEntry | undefined;
  name: string;
  label?: string;
  description?: string;
  badge?: string;
  onToggle: (open: boolean) => void;
  open?: boolean;
  children?: Snippet;
} = $props();

const plugin = $derived(!!children);
const choices = $derived(!plugin && option?.type?.startsWith('one of '));
const optionId = $derived(`opt-${option?.name ?? name}`);
</script>

<li>
  <details
    id={`opt-${name}`}
    class="border-b border-line target:bg-selected/50 has-[>summary:target]:bg-selected/50"
    {open}
    ontoggle={(event) => {
      if (event.currentTarget.isConnected && event.currentTarget.open !== open) {
        onToggle(event.currentTarget.open);
      }
    }}
  >
    <summary
      id={name !== option?.name && option ? optionId : undefined}
      class={`grid cursor-pointer list-none grid-cols-[auto_minmax(0,1fr)] items-start gap-x-3 gap-y-1 rounded-md py-3.5 hover:bg-panel @min-[30rem]:grid-cols-[auto_minmax(0,1fr)_auto] @min-[62rem]:grid-cols-[auto_minmax(0,28%)_minmax(0,1fr)_9rem] @min-[62rem]:gap-x-5 [&::-webkit-details-marker]:hidden ${focusClass}`}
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
            'col-start-2 text-sm/5 @min-[30rem]:col-end-[-1] @min-[62rem]:col-end-4 text-muted wrap-anywhere @min-[62rem]:col-start-3 @min-[80rem]:text-[15px]/6',
            !open && 'line-clamp-2',
          ]}
        >
          {description}
        </span>
      {/if}
      {#if badge}
        <span
          class="col-start-2 max-w-full justify-self-start rounded-md bg-panel px-2 py-0.5 text-xs/5 text-muted wrap-anywhere @min-[30rem]:col-start-3 @min-[30rem]:row-start-1 @min-[30rem]:max-w-36 @min-[30rem]:justify-self-end @min-[62rem]:col-start-4"
        >
          {#if option?.sunbird?.badge}<span class="sr-only">Platforms: </span>{/if}
          {choices ? 'enum' : badge}
        </span>
      {/if}
    </summary>
    {#if open}
      <div class="pb-4 text-sm @min-[30rem]:pl-7 @min-[62rem]:pl-9">
        {#if option}
          {#if plugin}
            <CodeBlock code={`${option.name} = true;`} {label} compact wrap />
            {#if option.sunbird}
              <p class="max-w-[66ch] text-muted">{stringifyDocValue(option.description)}</p>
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
                <div class="flex min-w-0 flex-wrap items-baseline gap-2">
                  <dt class="text-muted">Default</dt>
                  <dd class="min-w-0">
                    <code class={literalCodeClass}>{stringifyDocValue(option.default)}</code>
                  </dd>
                </div>
              {/if}
              {#if !plugin && option.example != null}
                <div class="flex min-w-0 flex-wrap items-baseline gap-2">
                  <dt class="text-muted">Example</dt>
                  <dd class="min-w-0">
                    <code class={literalCodeClass}>{stringifyDocValue(option.example)}</code>
                  </dd>
                </div>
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
              {#if option.sunbird}
                <a class={`inline-flex min-h-9 items-center ${linkClass}`} href="#sec-sunbird"
                  >Sunbird setup</a
                >
              {:else if option.category === 'moonlight'}
                <a class={`inline-flex min-h-9 items-center ${linkClass}`} href="#sec-moonlight"
                  >Moonlight setup</a
                >
              {/if}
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
