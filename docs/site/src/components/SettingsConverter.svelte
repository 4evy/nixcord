<script lang="ts">
import ArrowRight from '@lucide/svelte/icons/arrow-right';
import Copy from '@lucide/svelte/icons/copy';
import { linkClass, paragraphClass, topSectionClass } from '../classes';
import type { ConverterResult } from '../converter';

let selectedMod = $state('Vencord');
const editorClass =
  'h-32 min-h-24 @min-[42rem]:h-52 w-full resize-y rounded-md border border-line bg-panel p-4 font-mono text-base/6 sm:text-[13px] text-ink outline-none focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-accent';
const pathsClass =
  'divide-y divide-line border-y border-line [&>div]:grid [&>div]:gap-1 [&>div]:py-2 @min-[34rem]:[&>div]:grid-cols-[8rem_1fr] [&_dt]:font-medium [&_dd]:text-muted';

const example = $derived(
  selectedMod === 'Sunbird'
    ? '{ "enabled": ["call-timer"] }'
    : selectedMod === 'Equicord (Phoenix)'
      ? '{ "plugins.CallTimer.enabled": true, "plugins.CallTimer.showSeconds": false }'
      : selectedMod === 'Moonlight'
        ? '{ "extensions": { "callTimer": true } }'
        : '{ "HideMedia": { "enabled": true } }'
);

// Only the built-in example follows changes to the selected mod
let typedInput = $state<string | null>('');
const input = $derived(typedInput ?? example);
let result = $state.raw<ConverterResult>();
const output = $derived(result?.output ?? '');
let error = $state('');
let copyState = $state<'idle' | 'copied' | 'failed'>('idle');

$effect(() => {
  input;
  result = undefined;
  error = '';
  copyState = 'idle';
});

let converting = $state(false);

async function convert() {
  converting = true;
  error = '';
  copyState = 'idle';

  try {
    const { convertSettingsJsonToNix } = await import('../converter');
    result = convertSettingsJsonToNix(input);
  } catch (conversionError) {
    result = undefined;
    error = conversionError instanceof Error ? conversionError.message : 'Could not convert JSON.';
  } finally {
    converting = false;
  }
}

async function copyOutput() {
  if (!output) return;

  try {
    await navigator.clipboard.writeText(output);
    copyState = 'copied';
  } catch {
    copyState = 'failed';
  }
}
</script>

<section class={topSectionClass} aria-labelledby="sec-converter">
  <h2 id="sec-converter" class="mb-4">Convert settings</h2>
  <p class="text-muted">
    Paste a Moonlight branch file or a Vencord or Equicord backup,
    settings file, or plugins object.
    On Phoenix, use Equicord’s <code>settings.json</code> or Sunbird’s
    <code>plugins.json</code>.
  </p>
  <details class="mt-1 text-sm/6">
    <summary class="cursor-pointer py-2 font-medium text-accent">Find your settings file</summary>
    <div class="my-2 rounded-md border border-line p-4 @min-[40rem]:p-6">
      <fieldset>
        <legend class="sr-only">Mod</legend>
        <div class="flex flex-wrap gap-2">
          {#each ['Vencord', 'Equicord', 'Moonlight', 'Equicord (Phoenix)', 'Sunbird'] as mod}
            <label
              class="cursor-pointer rounded-sm border border-line px-3 py-2 font-medium hover:border-accent has-checked:bg-selected has-checked:text-accent has-focus-visible:outline-2 has-focus-visible:outline-accent"
            >
              <input class="sr-only" type="radio" name="settings-mod" value={mod} bind:group={selectedMod}>
              {mod}
            </label>
          {/each}
        </div>
      </fieldset>
      {#if selectedMod === 'Equicord (Phoenix)'}
        <p class={paragraphClass}>
          Open <code>~/.local/share/equicord/settings/settings.json</code>.
          Paste the whole file, including flat keys like
          <code>plugins.CallTimer.enabled</code>.
        </p>
      {:else if selectedMod === 'Moonlight'}
        <p class={paragraphClass}>
          Open <code>stable.json</code> or the file named after your Discord
          branch, such as <code>canary.json</code>.
        </p>
        <dl class={pathsClass}>
          <div>
            <dt>Linux</dt>
            <dd><code>~/.config/moonlight-mod/stable.json</code></dd>
          </div>
          <div>
            <dt>macOS</dt>
            <dd><code>~/Library/Application Support/moonlight-mod/stable.json</code></dd>
          </div>
        </dl>
      {:else if selectedMod === 'Sunbird'}
        <p class={paragraphClass}>
          Open <code>plugins.json</code> in the Sunbird data directory.
        </p>
        <dl class={pathsClass}>
          <div>
            <dt>Linux</dt>
            <dd><code>~/.local/share/discord-phoenix/sunbird/plugins.json</code></dd>
          </div>
          <div>
            <dt>macOS</dt>
            <dd><code>~/Library/Application Support/libdiscord/sunbird/plugins.json</code></dd>
          </div>
        </dl>
        <p class={paragraphClass}>
          If set, use <code>$PHOENIX_HOME/plugins.json</code> first, then
          <code>$LIBDISCORD_DATA_DIR/sunbird/plugins.json</code>. On Linux,
          <code>$XDG_DATA_HOME</code> replaces <code>~/.local/share</code>.
        </p>
      {:else}
        <p class={paragraphClass}>
          In Discord, open <strong>{selectedMod} → Open Settings Folder</strong>
          and find <code>settings.json</code>. Desktop Discord uses these
          paths by default.
        </p>
        <dl class={pathsClass}>
          <div>
            <dt>Linux</dt>
            <dd><code>~/.config/{selectedMod}/settings/settings.json</code></dd>
          </div>
          <div>
            <dt>macOS</dt>
            <dd><code>~/Library/Application Support/{selectedMod}/settings/settings.json</code></dd>
          </div>
          <div>
            <dt>Flatpak Stable</dt>
            <dd><code>~/.var/app/com.discordapp.Discord/config/{selectedMod}/settings/settings.json</code></dd>
          </div>
        </dl>
        <p class={paragraphClass}>
          On Linux, <code>$XDG_CONFIG_HOME</code> replaces <code>~/.config</code>
          when set. Flatpak uses its own value. Other clients and
          <code>{selectedMod.toUpperCase()}_USER_DATA_DIR</code> or
          <code>DISCORD_USER_DATA_DIR</code> overrides can change the path.
        </p>
        <p class={paragraphClass}>
          To export a backup, open <strong>Backup &amp; Restore</strong> and
          select <strong>{selectedMod === 'Vencord' ? 'Export Settings' : 'Export All Settings'}</strong>.
          On the web, check your downloads.
        </p>
      {/if}
    </div>
  </details>

  <form
    onsubmit={(event) => {
      event.preventDefault();
      convert();
    }}
  >
    <div class="mt-3 grid min-w-0 gap-4 @min-[42rem]:grid-cols-2">
      <label class="block">
        <span class="mb-2 block text-[0.95rem] font-semibold text-ink"
          >Settings JSON</span
        >
        <textarea
          class={editorClass}
          aria-invalid={error ? true : undefined}
          aria-describedby={error ? 'converter-error' : undefined}
          required
          readonly={converting}
          bind:value={() => input, (value) => (typedInput = value)}
          spellcheck="false"
          placeholder={example}
        ></textarea>
      </label>

      <label class="block">
        <span class="mb-2 block text-[0.95rem] font-semibold text-ink">Nix configuration</span>
        <textarea
          class={editorClass}
          value={output}
          readonly
          spellcheck="false"
        ></textarea>
      </label>
    </div>

    <button
      type="button"
      class={`mt-2 cursor-pointer text-sm ${linkClass}`}
      disabled={converting}
      onclick={() => (typedInput = input ? '' : null)}
    >{input ? 'Clear input' : `Try the ${selectedMod} example`}</button>
    <p class="mt-2 text-sm/6 text-muted">
      Your browser detects the format and converts the file locally. Remove
      secrets before saving the Nix configuration. Enable the client and
      select its mod separately.
    </p>
    <div class="mt-4 flex flex-wrap items-center gap-3">
      <button
        class="inline-flex min-h-11 cursor-pointer items-center gap-2 rounded-sm bg-accent px-4 py-2 text-sm font-semibold text-on-accent hover:opacity-90 disabled:cursor-not-allowed disabled:opacity-50"
        type="submit"
        disabled={converting || !input.trim()}
      >
        <ArrowRight size={16} aria-hidden="true" />
        {converting ? 'Converting…' : 'Convert'}
      </button>
      <button
        class="inline-flex min-h-11 cursor-pointer items-center gap-2 rounded-sm border border-line bg-page px-4 py-2 text-sm font-semibold hover:bg-panel disabled:cursor-not-allowed disabled:opacity-50"
        type="button"
        disabled={!output}
        onclick={copyOutput}
      >
        <Copy size={16} aria-hidden="true" />
        Copy Nix
      </button>

      {#if copyState === 'copied'}
        <p class="m-0 text-sm text-[#1f7a3a] dark:text-[#8fdda3]" role="status">Copied</p>
      {:else if copyState === 'failed'}
        <p class="m-0 text-sm text-[#9a4f13] dark:text-[#f0b77b]" role="status">
          Could not copy. Select the output and copy it manually.
        </p>
      {/if}
    </div>

    <p class="sr-only" role="status">{output ? 'Nix configuration ready to copy.' : ''}</p>
    {#if result?.requiredSunbirdBundles?.length}
      <p class="my-3 text-sm" role="status">
        The Sunbird catalog doesn't include
        <code>{result.requiredSunbirdBundles.join(', ')}</code>.
        Add the required bundles to
        <a class={linkClass} href="#opt-programs.nixcord.discord.phoenix.sunbird.userPlugins">discord.phoenix.sunbird.userPlugins</a>
        before rebuilding.
      </p>
    {/if}
    {#if error}
      <p
        id="converter-error"
        class="my-4 wrap-anywhere rounded-r-sm border-l-4 border-[#ff6700] bg-orange-50 px-4 py-3 text-neutral-950 dark:bg-[#2a1d18] dark:text-neutral-100"
        role="alert"
      >
        {error}
      </p>
    {/if}
  </form>
  <details class="mt-3 text-sm/6">
    <summary class="cursor-pointer py-2 font-medium text-accent">Where plugin settings go</summary>
    <p class={paragraphClass}>
      On Electron, Vencord and Equicord options go in <code>config.plugins</code>.
      Unrecognized plugin settings go in <code>extraConfig.plugins</code>.
      The converter skips defaults, disabled switches and unknown plugins
      with only an enable switch. It keeps nonempty <code>quickCss</code>
      and skips other client preferences.
    </p>
    <p class={paragraphClass}>
      <a class={linkClass} href="#sec-moonlight">Moonlight</a> extensions go in
      <code>config.plugins.moonlight</code>. Global preferences, unknown
      extensions and extra settings stay in <code>moonlight.settings</code>.
      Install third-party extensions separately.
    </p>
    <p class={paragraphClass}>
      On Phoenix, Equicord plugin options go in
      <code>config.plugins.equicordPhoenix</code>. Other keys stay
      flat in <code>discord.phoenix.equicord.settings</code>.
    </p>
    <p class={paragraphClass}>
      <a class={linkClass} href="#sec-sunbird">Sunbird</a> preferences go in
      <code>config.plugins.sunbird</code>. Only entries in
      <code>enabled</code> or <code>disabled</code> set <code>enable</code>.
      Explicitly enable any omitted default plugins in Nix to bundle them.
      Configure custom bundles in <code>discord.phoenix.sunbird.userPlugins</code>.
    </p>
  </details>
</section>
