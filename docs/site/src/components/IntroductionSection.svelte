<script lang="ts">
import {
  exampleClass,
  linkClass,
  paragraphClass,
  stepsClass,
  subheadingClass,
  topSectionClass,
} from '../classes';
import {
  browserExample,
  configurationExample,
  goofcordExample,
  legcordExample,
  phoenixExample,
  userPluginsExample,
} from '../content';
import CodeBlock from './CodeBlock.svelte';
import Guide from './Guide.svelte';
import InstallationGuide from './InstallationGuide.svelte';
import TitlePage from './TitlePage.svelte';

let selectedSetup = $state('home-manager');

const noteClass = 'my-4 max-w-[66ch] border-l-2 border-accent pl-4 text-sm/6 text-muted';
const rowsClass =
  'max-w-[72ch] divide-y divide-line text-[15px]/6 [&>div]:grid [&>div]:gap-1 [&>div]:py-3 @min-[38rem]:[&>div]:grid-cols-[12rem_1fr] [&_dt]:font-medium [&_dd]:text-muted';
</script>

<section class={topSectionClass} aria-labelledby="sec-introduction">
  <TitlePage id="sec-introduction" title="Setup and configuration" level={2} />
  <p id="sec-preface" class="mb-6 max-w-[66ch] text-pretty text-muted">
    <strong id="prerequisites" class="font-semibold text-ink">Prerequisites</strong>
    <br>
    Start with a working Home Manager, Hjem, NixOS, or nix-darwin configuration.
    You can use the system modules directly.
  </p>

  <div class="border-t border-line">
    <Guide id="getting-started">
      <InstallationGuide bind:selectedSetup />
    </Guide>

    <Guide id="without-flakes">
      <InstallationGuide withoutFlakes bind:selectedSetup />
    </Guide>

    <Guide id="sec-migration">
      <p class={paragraphClass}>
        Under <code>programs.nixcord</code>, keep <code>enable = true</code>
        and explicitly enable each client you want. Replace the old client
        options below before rebuilding. Nix no longer accepts those names.
      </p>
      <dl class={rowsClass}>
        <div>
          <dt>Discord Electron</dt>
          <dd>
            Replace <code>discord.enable = true</code> with
            <code>discord.electron.enable = true</code>. Add it if you relied
            on the old default. If you only use another client, remove
            <code>discord.enable = false</code> and any old Electron settings.
            Move Electron options such as <code>discord.branches</code> to
            <code>discord.electron.branches</code>. Remove
            <code>discord.silenceNoModClientWarning</code>; unmodded clients
            no longer trigger a warning.
          </dd>
        </div>
        <div>
          <dt>Client mods</dt>
          <dd>
            Replace <code>discord.vencord.enable = true</code> with
            <code>discord.electron.clientMod = "vencord"</code>. Use
            <code>"equicord"</code> for Equicord. Replace Legcord’s mod
            switches with <code>legcord.clientMod</code> in the same way.
            For Phoenix, replace <code>discord.phoenix.sunbird.enable</code>
            or <code>discord.phoenix.equicord.enable</code> with
            <code>discord.phoenix.clientMod</code> set to <code>"sunbird"</code>
            or <code>"equicord"</code>. Omit the selector for no mod.
          </dd>
        </div>
        <div>
          <dt>Mod packages</dt>
          <dd>
            Move <code>discord.vencord.package</code> to
            <code>vencord.package</code> and <code>discord.equicord.package</code>
            to <code>equicord.package</code>. Phoenix keeps its own packages.
          </dd>
        </div>
        <div>
          <dt>Plugins and themes</dt>
          <dd>
            Move <code>discord.phoenix.sunbird.config.plugins</code> to
            <code>config.plugins.sunbird</code> and
            <code>discord.phoenix.equicord.config.plugins</code> to
            <code>config.plugins.equicordPhoenix</code>. Keep the plugin
            names and settings. Move <code>discord.phoenix.sunbird.config.themes</code>
            to <code>discord.phoenix.sunbird.themes</code>. Electron plugin
            paths under <code>config.plugins</code> stay the same.
          </dd>
        </div>
      </dl>
    </Guide>

    <Guide id="sec-moonlight">
      <div class={exampleClass}>
        <div>
          <p class={paragraphClass}>
            In <code>programs.nixcord</code>, select Moonlight instead of
            Vencord or Equicord. Rebuild and restart Discord. This example
            adds a call timer and hides line numbers in code blocks.
          </p>
          <p class={paragraphClass}>
            Use the extension ID under <code>config.plugins.moonlight</code>.
            Put settings like
            <a class={linkClass} href="#opt-programs.nixcord.config.plugins.moonlight.betterCodeblocks.lineNumbers">
              <code>lineNumbers</code></a>
            alongside <code>enable</code>. Nixcord bundles enabled registry
            extensions and their dependencies. Leave core extensions unset
            to keep Moonlight’s defaults.
          </p>
          <p class={paragraphClass}>
            For global preferences, use
            <a class={linkClass} href="#opt-programs.nixcord.moonlight.settings">
              <code>moonlight.settings</code></a>.
          </p>
          <a class={linkClass} href="?category=moonlight#sec-options">Browse Moonlight plugins</a>
        </div>
        <CodeBlock
          code={`enable = true;
discord.electron = {
  enable = true;
  clientMod = "moonlight";
};
config.plugins.moonlight = {
  callTimer.enable = true;
  betterCodeblocks = {
    enable = true;
    lineNumbers = false;
  };
};`}
          label="Moonlight"
          wrap
        />
      </div>
    </Guide>

    <Guide id="sec-phoenix">
      <div class={exampleClass}>
        <div>
          <p class={paragraphClass}>
            Discord Phoenix runs natively on x86-64 and ARM64 Linux and
            Apple silicon macOS. Try it without installing a module.
          </p>
          <CodeBlock code="nix run github:4evy/nixcord#discord-phoenix" language="shell" compact wrap />

          <h4 class={subheadingClass}>Install Phoenix</h4>
          <ol class={stepsClass}>
            <li>
              <a class={linkClass} href="#getting-started">Import Nixcord</a>
              and replace your Discord settings with this example.
            </li>
            <li>
              Allow <code>discord-phoenix</code> where you configure Nixpkgs.
              For system modules, keep <code>programs.nixcord.user</code>.
            </li>
            <li>Rebuild and open Phoenix.</li>
          </ol>
          <details class="mt-4 text-sm/6">
            <summary class="cursor-pointer font-medium text-accent">
              Patches, Linux FHS, and running both clients
            </summary>
            <p class={paragraphClass}>
              Phoenix ships unpatched. To apply the account access and
              build expiry patches with or without Equicord-2, enable
              <a class={linkClass} href="#opt-programs.nixcord.discord.phoenix.patch.enable">
                <code>discord.phoenix.patch.enable</code></a>.
              Patched builds may lag behind the unpatched release.
              To try patched Phoenix without a mod, run:
            </p>
            <CodeBlock code="nix run github:4evy/nixcord#discord-phoenix-patched" language="shell" compact wrap />
            <p class={paragraphClass}>
              Linux runs Phoenix directly. For an FHS environment, override
              the <a class={linkClass} href="#opt-programs.nixcord.discord.phoenix.package">Phoenix package</a>
              with <code>useFHSEnv = true</code>.
            </p>
            <p class={paragraphClass}>
              On x86-64 Linux and Apple silicon macOS, set
              <code>discord.electron.enable = true</code> and allow both
              <code>discord</code> and <code>discord-phoenix</code> to
              install both clients.
            </p>
          </details>
        </div>
        <CodeBlock code={phoenixExample} label="Discord Phoenix" wrap />
      </div>

      <h4 class={subheadingClass}>Add Sunbird plugins</h4>
      <p class={paragraphClass}>
        Uncomment the <a class={linkClass} href="https://sunbird.tools/">Sunbird</a>
        settings above. On macOS, also allow <code>"insert-dylib"</code>.
        Rebuild and reopen Phoenix. Browse plugins in
        <strong>User Settings → Sunbird Settings</strong>.
      </p>
      <p class={noteClass}>
        Sunbird provides its own patches. Nixcord selects a
        compatible Phoenix build and reapplies your
        settings on activation. Electron settings, Quick CSS, and Vencord
        or Equicord plugins don’t transfer.
      </p>
      <dl class={rowsClass}>
        <div>
          <dt>Plugin settings</dt>
          <dd>
            Under <code>config.plugins.sunbird</code>, use Sunbird’s
            original plugin IDs. Set <code>enable = true</code> to bundle
            and enable a catalog plugin, <code>false</code> to disable it,
            or leave it at <code>null</code> to keep its default. Set
            preferences such as
            <a class={linkClass} href="#opt-programs.nixcord.config.plugins.sunbird.message-latency.threshold">
              <code>message-latency.threshold</code></a>
            beside <code>enable</code>. Nixcord checks known preferences
            and also accepts new keys and custom plugin IDs.
          </dd>
        </div>
        <div>
          <dt>Custom bundles</dt>
          <dd>
            Map each plugin ID to a compiled <code>.js</code> or
            <code>.wasm</code> file in
            <a class={linkClass} href="#opt-programs.nixcord.discord.phoenix.sunbird.userPlugins">
              <code>discord.phoenix.sunbird.userPlugins</code></a>.
            Enable the same ID in <code>config.plugins.sunbird</code>.
          </dd>
        </div>
        <div>
          <dt>Native themes</dt>
          <dd>
            Add theme files to
            <a class={linkClass} href="#opt-programs.nixcord.discord.phoenix.sunbird.themes">
              <code>discord.phoenix.sunbird.themes</code></a>.
            Set <code>config.plugins.sunbird.desktop-themes.enable = true</code> and
            select a theme in Sunbird.
          </dd>
        </div>
      </dl>
      <div class="mt-4 flex flex-wrap gap-x-6 text-sm font-medium">
        <a class={linkClass} href="?category=sunbird#sec-options">Browse Sunbird plugins</a>
        <a class={linkClass} href="#sec-converter">Convert <code>plugins.json</code></a>
      </div>

      <h4 class={subheadingClass}>Add Equicord Phoenix plugins</h4>
      <div class={exampleClass}>
        <div>
          <p class={paragraphClass}>
            On x86-64 Linux and Apple silicon macOS, you can use the
            experimental Equicord-2 runtime instead of Sunbird. Add this
            block inside <code>programs.nixcord</code> above. On macOS,
            also allow <code>"insert-dylib"</code>.
          </p>
          <p class={paragraphClass}>
            Phoenix has its own plugin options, separate from Electron.
            For settings without a typed option, use quoted dotted keys in
            <a class={linkClass} href="#opt-programs.nixcord.discord.phoenix.equicord.settings">
              <code>discord.phoenix.equicord.settings</code></a>.
            These keys override typed values.
          </p>
          <a class={linkClass} href="?category=equicord-phoenix#sec-options">
            Browse Equicord Phoenix plugins
          </a>
        </div>
        <CodeBlock
          code={`discord.phoenix.clientMod = "equicord";
config.plugins.equicordPhoenix.callTimer = {
  enable = true;
  format = "human";
  showSeconds = true;
};`}
          label="Equicord Phoenix"
          wrap
        />
      </div>
    </Guide>

    <Guide id="sec-configuration">
      <div class={exampleClass}>
        <div>
          <p class={paragraphClass}>
            Enable Discord Electron with <code>discord.electron.enable</code>.
            Set <code>discord.electron.clientMod</code> to <code>"vencord"</code>,
            <code>"equicord"</code>, or
            <a class={linkClass} href="#sec-moonlight"><code>"moonlight"</code></a>.
            Leave it at <code>null</code> for
            an unmodded client. This example uses Vencord with both Discord
            and Vesktop.
          </p>
          <p class={paragraphClass}>
            Vesktop uses Vencord and Equibop uses Equicord. To install
            either client alone, enable it and omit the Electron block.
            For either Discord client, set <code>installPackage = false</code>
            in its block to manage settings and use its
            <code>finalPackage</code> elsewhere without installing it.
          </p>
          <aside class={noteClass} aria-label="Managed settings">
            Use the Nix names in the
            <a class={linkClass} href="#sec-options">option reference</a>.
            Changes in the client’s Plugins menu may be blocked or
            overwritten when you apply your configuration.
          </aside>

          <h4 class={subheadingClass}>Where settings go</h4>
          <dl class="space-y-2 text-sm/6 [&_dt]:font-mono [&_dd]:text-muted">
            <div><dt>config.plugins</dt><dd>Vencord and Equicord plugins for Electron</dd></div>
            <div><dt>config.plugins.moonlight</dt><dd>Moonlight extensions for Electron</dd></div>
            <div><dt>config.plugins.sunbird</dt><dd>Sunbird plugins for Phoenix</dd></div>
            <div><dt>config.plugins.equicordPhoenix</dt><dd>Equicord plugins for Phoenix</dd></div>
            <div><dt>extraConfig</dt><dd>Settings missing from the reference</dd></div>
            <div><dt>vesktopConfig</dt><dd>Overrides for Vesktop only</dd></div>
            <div><dt>vesktop.settings</dt><dd>Native preferences such as tray behavior</dd></div>
          </dl>
        </div>
        <CodeBlock code={configurationExample} label="Discord and Vesktop" wrap />
      </div>

      <h4 class={subheadingClass}>Apply a theme</h4>
      <dl class={rowsClass}>
        <div>
          <dt>Quick CSS</dt>
          <dd>Set <code>quickCss</code> and <code>config.useQuickCss = true</code>.</dd>
        </div>
        <div>
          <dt>Online theme</dt>
          <dd>Add the URL to <code>config.themeLinks</code>.</dd>
        </div>
        <div>
          <dt>Local theme</dt>
          <dd>
            Set <code>config.themes.myTheme = ./my-theme.css</code> and
            add <code>"myTheme.css"</code> to <code>config.enabledThemes</code>.
          </dd>
        </div>
      </dl>
      <details class="mt-4 max-w-[66ch]">
        <summary class="cursor-pointer font-medium text-accent">Install multiple Discord branches</summary>
        <p class={paragraphClass}>
          Branches share mod settings and package options. You can also
          include <code>"development"</code>.
        </p>
        <CodeBlock code={'discord.electron.branches = [ "stable" "ptb" "canary" ];'} compact wrap />
      </details>
    </Guide>

    <Guide id="sec-user-plugins">
      <div class={exampleClass}>
        <div>
          <ol class={stepsClass}>
            <li>Add each plugin’s source to <code>userPlugins</code>.</li>
            <li>
              Replace <code>COMMIT</code> with a full 40-character hash.
              Branches and tags won’t work.
            </li>
            <li>
              Enable the plugin by its declared name in
              <code>extraConfig.plugins</code>.
            </li>
          </ol>
          <h4 class={subheadingClass}>Supported sources</h4>
          <p class={paragraphClass}>
            Use a shorthand for GitHub, GitLab, Codeberg, SourceHut, or
            Bitbucket. For other hosts, use a <code>git+</code> URL.
          </p>
          <p class={paragraphClass}>
            Local sources can be Nix paths or derivations. Absolute path
            strings require <code>--impure</code> with flakes.
          </p>
        </div>
        <CodeBlock code={userPluginsExample} label="Plugin sources" wrap />
      </div>
    </Guide>

    <Guide id="sec-browser">
      <div class={exampleClass}>
        <div>
          <p class={paragraphClass}>
            <a class={linkClass} href="#getting-started">Import Nixcord</a>
            and use this configuration for Chromium without desktop Discord.
            For Equicord, set <code>browser.client = "equicord"</code>.
          </p>
          <p class={paragraphClass}>
            <a class={linkClass} href="#opt-programs.nixcord.browser.extraConfig">
              <code>browser.extraConfig</code></a> overrides
            <code>config</code> and <code>extraConfig</code> for the browser.
            Desktop overrides such as <code>vesktopConfig</code> don’t apply.
          </p>
        </div>
        <CodeBlock code={browserExample} label="Browser only" wrap />
      </div>
      <h4 class={subheadingClass}>Load the bundled extension</h4>
      <ol class={stepsClass}>
        <li>
          Build
          <a class={linkClass} href="#opt-programs.nixcord.browser.finalPackage">
            <code>config.programs.nixcord.browser.finalPackage</code></a>
          from your evaluated configuration.
        </li>
        <li>
          Open <code>chrome://extensions</code>, disable other copies of
          Vencord or Equicord, and turn on <strong>Developer mode</strong>.
        </li>
        <li>
          Choose <strong>Load unpacked</strong>, select the package’s Nix
          store directory, and reload Discord. Repeat this step with the
          new path after each rebuild.
        </li>
      </ol>
      <p class={paragraphClass}>
        The extension bundles settings, Quick CSS, local themes, and
        <a class={linkClass} href="#sec-user-plugins">custom plugins</a>.
        Each page load applies declared settings and keeps the rest.
        Chromium stores network rules in your profile, so the extension
        can stay in the read-only Nix store.
      </p>
      <details class="mt-5">
        <summary class="cursor-pointer font-medium text-accent">
          Use an existing extension instead
        </summary>
        <p class={paragraphClass}>
          Export a backup without building the extension. It includes
          settings, Quick CSS, and online themes. Local theme files and
          custom plugin code stay outside the backup.
        </p>
        <aside class={noteClass} aria-label="Import behavior">
          <strong>Back up your current settings first.</strong> Vencord
          replaces settings and Quick CSS, even when the imported CSS is
          empty. Equicord merges settings and ignores empty CSS.
        </aside>
        <ol class={stepsClass}>
          <li>
            Apply your configuration. Find the JSON path in
            <a class={linkClass} href="#opt-programs.nixcord.browser.settingsFile">
              <code>config.programs.nixcord.browser.settingsFile</code></a>.
          </li>
          <li>
            In the mod’s <strong>Backup &amp; Restore</strong> menu, import
            the file. In Equicord choose <strong>Import All Settings</strong>.
          </li>
          <li>Reload Discord. Import again after changing your configuration.</li>
        </ol>
      </details>
    </Guide>

    <Guide id="sec-legcord">
      <aside class={noteClass} aria-label="Legcord end of life">
        <strong><a class={linkClass} href="https://pzurek.dev/blog/the-end-of-legcord/">Legcord is being retired.</a></strong>
        Its maintainers now accept only critical bug fixes and security fixes.
        Switch to <a class={linkClass} href="#sec-phoenix">Discord Phoenix</a>
        or another client before Discord shuts down its current web app.
      </aside>
      <div class={exampleClass}>
        <div>
          <p class={paragraphClass}>
            This installs <a class={linkClass} href="https://redirect.github.com/Legcord/Legcord">Legcord</a>
            with Vencord and minimizes it to the tray.
          </p>
          <p class={paragraphClass}>
            For Equicord, set <code>legcord.clientMod = "equicord"</code>.
            Both mods bundle your custom plugins. Omit <code>clientMod</code>
            to run Legcord without a mod.
          </p>
        </div>
        <CodeBlock code={legcordExample} label="Legcord" wrap />
      </div>
    </Guide>

    <Guide id="sec-goofcord">
      <div class={exampleClass}>
        <div>
          <p class={paragraphClass}>
            <a class={linkClass} href="https://redirect.github.com/Milkshiift/GoofCord">GoofCord</a>
            uses Vencord by default. Set
            <code>goofcord.clientMod = "equicord"</code> to bundle Equicord
            with your plugin settings.
          </p>
          <p class={noteClass}>Nixcord adds Apple silicon macOS support to the Nixpkgs package.</p>
        </div>
        <CodeBlock code={goofcordExample} label="GoofCord" wrap />
      </div>
    </Guide>

    <Guide id="sec-dorion">
      <p class={paragraphClass}>
        Under <code>programs.nixcord</code>, set <code>enable = true</code>
        and <code>dorion.enable = true</code>.
      </p>
      <p class={paragraphClass}>
        Apply your configuration and open Dorion. Nixcord’s Dorion package
        loads your Vencord settings before you sign in. Restart Dorion after
        applying changes.
      </p>
      <p class={noteClass}>
        If you install Dorion separately, use
        <code>programs.nixcord.finalPackage.dorion</code> for the same
        startup behavior. With an unpatched package, open your profile once,
        quit Dorion and reapply your configuration. On Hjem, also run
        <code>nixcord-setup-dorion</code> after applying changes. On Linux,
        Dorion 7 uses a one-time plugin and reloads if settings changed.
      </p>
      <aside class={noteClass} aria-label="Dorion compatibility">
        Linux releases before Dorion 7 use WebKitGTK and calls may fail. Check
        <a class={linkClass} href="https://redirect.github.com/SpikeHD/Dorion">Dorion’s compatibility notes</a>
        before relying on voice or video.
      </aside>
    </Guide>
  </div>
</section>
