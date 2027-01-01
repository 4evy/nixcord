<script lang="ts">
import { exampleClass, linkClass, paragraphClass, subheadingClass } from '../classes';
import setup from '../examples/sunbird.nix?raw';
import { sunbirdPluginCount, sunbirdPluginPrefix } from '../options';
import CodeBlock from './CodeBlock.svelte';
</script>

<div class={exampleClass}>
  <div>
    <p class={paragraphClass}>
      <a class={linkClass} href="https://sunbird.tools/">Sunbird</a> runs
      plugins inside <a class={linkClass} href="#sec-phoenix">Discord Phoenix</a>.
      In this setup Enter starts a new line,
      <a class={linkClass} href={`#opt-${sunbirdPluginPrefix}.ctrl-enter-send.enable`}>Ctrl+Enter sends</a>
      and a <a class={linkClass} href={`#opt-${sunbirdPluginPrefix}.call-timer.enable`}>timer</a>
      shows how long you’ve been on a call.
    </p>
    <h4 class={subheadingClass}>Try it first</h4>
    <CodeBlock code="nix run github:4evy/nixcord#discord-phoenix-sunbird" language="shell" wrap />
    <p class={paragraphClass}>
      This launches Phoenix with Sunbird. To apply the example,
      <a class={linkClass} href="#getting-started">import Nixcord</a>
      and replace the Electron configuration. Keep
      <code>programs.nixcord.user</code> for system modules.
      On macOS, uncomment <code>"insert-dylib"</code>.
      Rebuild, reopen Phoenix and check
      <strong>User Settings → Sunbird Settings</strong>.
    </p>
    <a class={linkClass} href="?category=sunbird#sec-options">
      Browse {sunbirdPluginCount} Sunbird plugins
    </a>
  </div>
  <CodeBlock code={setup} label="Phoenix with Sunbird" wrap />
</div>
