<script lang="ts">
import Check from '@lucide/svelte/icons/check';
import Copy from '@lucide/svelte/icons/copy';
import FileCode from '@lucide/svelte/icons/file-code';
import hljs from 'highlight.js/lib/core';
import ini from 'highlight.js/lib/languages/ini';
import json from 'highlight.js/lib/languages/json';
import nix from 'highlight.js/lib/languages/nix';
import shell from 'highlight.js/lib/languages/shell';
import typescript from 'highlight.js/lib/languages/typescript';
import { onDestroy } from 'svelte';
import { focusClass } from '../classes';

let {
  code,
  language = 'nix',
  label,
  wrap = false,
  compact = false,
}: {
  code: string;
  language?: string;
  label?: string;
  wrap?: boolean;
  compact?: boolean;
} = $props();

let copyState = $state<'idle' | 'copied' | 'failed'>('idle');
let resetTimer: ReturnType<typeof setTimeout> | undefined;
const languageLabels: Record<string, string> = {
  json: 'JSON',
  nix: 'Nix',
  shell: 'Terminal',
  typescript: 'TypeScript',
};
const displayLabel = $derived(label ?? languageLabels[language] ?? language);
const copyLabel = $derived(copyState === 'copied' ? 'Copied' : 'Copy');

onDestroy(() => clearTimeout(resetTimer));

$effect(() => {
  // Reset feedback when the selected installation example changes
  code;
  copyState = 'idle';
  clearTimeout(resetTimer);
});

async function copyCode() {
  clearTimeout(resetTimer);
  try {
    await navigator.clipboard.writeText(code.trimEnd());
    copyState = 'copied';
    resetTimer = setTimeout(() => {
      copyState = 'idle';
    }, 2500);
  } catch {
    copyState = 'failed';
  }
}

hljs.registerLanguage('ini', ini);
hljs.registerLanguage('nix', nix);
hljs.registerLanguage('json', json);
hljs.registerLanguage('typescript', typescript);
hljs.registerLanguage('shell', shell);

const highlighted = $derived(
  applyTokenClasses(hljs.highlight(code.trimEnd(), { language, ignoreIllegals: true }).value)
);

const tokenClasses: Record<string, string> = {
  'hljs-attr': 'text-accent',
  'hljs-built_in': 'text-accent',
  'hljs-comment': 'text-muted italic',
  'hljs-keyword': 'font-semibold text-accent',
  'hljs-literal': 'text-literal',
  'hljs-meta': 'text-muted',
  'hljs-number': 'text-literal',
  'hljs-operator': 'text-ink',
  'hljs-params': 'text-ink',
  'hljs-property': 'text-accent',
  'hljs-punctuation': 'text-ink',
  'hljs-string': 'text-string',
  'hljs-subst': 'text-ink',
  'hljs-symbol': 'text-literal',
  'hljs-title': 'text-accent',
  'hljs-type': 'text-literal',
  'hljs-variable': 'text-literal',
};

function applyTokenClasses(html: string) {
  return html.replace(/class="([^"]+)"/g, (_match, classNames: string) => {
    const classes = classNames
      .split(/\s+/)
      .flatMap((className) => tokenClasses[className]?.split(' ') ?? []);

    return classes.length > 0 ? `class="${Array.from(new Set(classes)).join(' ')}"` : '';
  });
}
</script>

<figure
  class={[
    'min-w-0 overflow-hidden border border-line bg-panel',
    compact ? 'grid grid-cols-[minmax(0,1fr)_auto] items-center rounded-sm' : 'my-5 rounded-md',
  ]}
>
  <figcaption
    class={[
      'flex items-center justify-between gap-3 py-1 pr-2 font-mono text-xs font-medium text-muted',
      compact ? 'col-start-2 row-start-1' : 'border-b border-line pl-4',
    ]}
  >
    <span class={compact ? 'sr-only' : 'inline-flex items-center gap-2'}>
      {#if displayLabel.endsWith('.nix')}
        <FileCode size={16} class="text-accent" aria-hidden="true" />
      {/if}
      {displayLabel}
    </span>
    <button
      type="button"
      class={`inline-flex min-h-9 ${compact ? 'min-w-9 @min-[50rem]:min-w-19' : 'min-w-19'} cursor-pointer items-center justify-center gap-1.5 rounded-md hover:bg-selected hover:text-ink ${focusClass}`}
      aria-label={`Copy ${displayLabel} code`}
      onclick={copyCode}
    >
      {#if copyState === 'copied'}
        <Check size={14} aria-hidden="true" />
      {:else}
        <Copy size={14} aria-hidden="true" />
      {/if}
      <span class={compact ? 'hidden @min-[50rem]:inline' : ''}>{copyLabel}</span>
    </button>
    <span class="sr-only" role="status"
      >{copyState === 'copied' ? 'Code copied to clipboard' : ''}</span
    >
  </figcaption>
  <!-- svelte-ignore a11y_no_noninteractive_tabindex (Keyboard scrolling) -->
  <pre
    tabindex={wrap ? undefined : 0}
    aria-label={`${displayLabel} code`}
    class={`m-0 max-w-full overflow-x-auto ${compact ? 'col-start-1 row-start-1 p-3.5' : 'p-4 sm:p-5'} font-mono text-[13px]/6 ${wrap ? 'whitespace-pre-wrap wrap-anywhere' : 'whitespace-pre'} ${focusClass}`}
  ><code class="font-mono text-ink">{@html highlighted}</code></pre>
  {#if copyState === 'failed'}
    <p class="col-span-full border-t border-line px-4 py-2 text-[13px]" role="status">
      Could not copy. Select the code and copy it manually.
    </p>
  {/if}
</figure>
