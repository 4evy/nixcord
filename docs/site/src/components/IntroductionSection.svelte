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
import dorionExample from '../examples/dorion.nix?raw';
import vesktopExample from '../examples/vesktop.nix?raw';
import BinaryCache from './BinaryCache.svelte';
import SunbirdFeature from './SunbirdFeature.svelte';
import CodeBlock from './CodeBlock.svelte';
import Guide from './Guide.svelte';
import InstallationGuide from './InstallationGuide.svelte';
import TitlePage from './TitlePage.svelte';

let selectedSetup = $state('home-manager');

const noteClass = 'my-4 border-l-2 border-accent pl-4 text-sm/6 text-muted';
const rowsClass =
  'divide-y divide-line text-[15px]/6 [&>div]:grid [&>div]:gap-1 [&>div]:py-3 @min-[38rem]:[&>div]:grid-cols-[12rem_1fr] [&_dt]:font-medium [&_dd]:text-muted';
</script>

<section class={topSectionClass} aria-labelledby="sec-introduction">
  <TitlePage id="sec-introduction" title="Getting started" level={2} />
  <p id="sec-preface" class="mb-6 text-muted">
    <strong id="prerequisites" class="font-semibold text-ink">Prerequisites.</strong>
    Start with a working Home Manager, Hjem, NixOS, or nix-darwin configuration.
    Choose one module to manage each user’s files. Home Manager and Hjem
    already know which user you’re configuring. The system modules need a
    username. Back up your existing settings before the first rebuild.
  </p>

  <div class="border-t border-line">
    <Guide id="getting-started">
      <InstallationGuide bind:selectedSetup />
    </Guide>

    <Guide id="without-flakes">
      <InstallationGuide withoutFlakes bind:selectedSetup />
    </Guide>

    <Guide id="binary-cache">
      <BinaryCache />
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
  </div>
</section>

<section class={topSectionClass} aria-labelledby="sec-clients">
  <TitlePage id="sec-clients" title="Clients and plugins" level={2} />
  <p class="mb-6 text-muted">
    The client is the app you open. A mod adds features to that app, and
    a plugin adds one feature to a mod. You can run Discord without a mod.
    Nixcord only installs the clients you enable. Client mods can violate
    Discord’s terms. Read the
    <a class={linkClass} href="https://vencord.dev/support/">Vencord FAQ</a>
    before using one.
  </p>
  <div class="border-t border-line">
    <Guide id="sec-configuration">
      <div class={exampleClass}>
        <div>
          <p class={paragraphClass}>
            Enable Discord Electron with <code>discord.electron.enable</code>.
            Set <code>discord.electron.clientMod</code> to <code>"vencord"</code>,
            <code>"equicord"</code>, or
            <a class={linkClass} href="#sec-moonlight"><code>"moonlight"</code></a>.
            Leave it at <code>null</code> to skip the mod. OpenASAR has
            its own switch and stays on by default. This example uses
            Vencord with both Discord and Vesktop. Keep the
            <code>discord</code> allowlist from
            <a class={linkClass} href="#getting-started">installation</a>.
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
          <dl class="space-y-2 text-sm/6 [&_dt]:font-mono [&_dt]:wrap-anywhere [&_dd]:text-muted">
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

      <h4 class={subheadingClass}>Show a call timer with Equicord</h4>
      <p class={paragraphClass}>
        Inside <code>programs.nixcord</code>, replace the Electron block
        with these lines and rebuild. Join a voice channel to see the timer.
        This version of CallTimer is exclusive to Equicord. For Phoenix,
        use the <a class={linkClass} href="#sec-phoenix">native plugin</a>.
      </p>
      <CodeBlock
        code={`discord.electron.enable = true;
discord.electron.clientMod = "equicord";
config.plugins.callTimer.enable = true;`}
        label="Equicord on Electron"
        wrap
      />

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
      <p class={paragraphClass}>
        For example, save your CSS as <code>midnight.css</code> next to
        your module. Add these lines inside <code>programs.nixcord</code>
        and rebuild. The attribute name determines the installed filename.
        For a Git-backed flake, include the CSS file in the repository.
      </p>
      <CodeBlock
        code={'config.themes.midnight = ./midnight.css;\nconfig.enabledThemes = [ "midnight.css" ];'}
        label="Local theme"
        wrap
      />
      <details class="mt-4">
        <summary class="cursor-pointer font-medium text-accent">Install multiple Discord branches</summary>
        <p class={paragraphClass}>
          Branches share mod settings and package options. You can also
          include <code>"development"</code>. The first branch sets
          the default profile directory and <code>finalPackage.discord</code>.
          Use <code>finalPackage.discordBranches.canary</code> to select
          Canary explicitly. Allow each package you enable in Nixpkgs,
          for example <code>discord</code>, <code>discord-ptb</code> and
          <code>discord-canary</code>.
        </p>
        <CodeBlock code={'discord.electron.branches = [ "stable" "ptb" "canary" ];'} compact wrap />
      </details>
      <details class="mt-4">
        <summary class="cursor-pointer font-medium text-accent">Desktop modules and launch arguments</summary>
        <p class={paragraphClass}>
          The following settings go inside <code>programs.nixcord</code>.
          Krisp is optional noise cancellation. Nixcord skips its download
          by default. The NDI video module includes FFmpeg 7 and is on by
          default. Disable it if you don’t use it. Give each command line
          argument its own string.
        </p>
        <CodeBlock
          code={`discord.electron = {
  enable = true;
  openASAR.enable = false;
  krisp.enable = true;
  ndi.enable = false;
  commandLineArgs = [ "--start-minimized" ];
};`}
          label="Electron without OpenASAR"
          wrap
        />
        <p class={paragraphClass}>
          Legacy Dispatch and Cloud Sync ship together on macOS. They
          default to off on Linux because they require the retired OpenSSL
          1.1 libraries. See
          <a class={linkClass} href="#opt-programs.nixcord.discord.electron.dispatch.enable">Dispatch settings</a>.
        </p>
      </details>
      <details class="mt-4">
        <summary class="cursor-pointer font-medium text-accent">Move a macOS profile</summary>
        <p class={paragraphClass}>
          Quit Discord before switching. Nixcord copies your existing
          profiles under <code>~/Library/Application Support/nixcord</code>
          and keeps the originals. macOS may ask for permission to read
          the old directory. To change the parent directory for every
          branch, set
          <a class={linkClass} href="#opt-programs.nixcord.discord.electron.appDataDir">appDataDir</a>.
          An explicit <code>discord.electron.configDir</code> takes priority
          and must end with the primary profile name, such as
          <code>discordcanary</code> for Canary.
        </p>
      </details>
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
            to keep Moonlight’s defaults. If you want to manage extensions
            in the app, omit both <code>config.plugins.moonlight</code>
            and <code>moonlight.settings</code>. Setting either replaces
            the branch file on activation.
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
              Copy the allowlist into your Nixpkgs configuration. Nix checks
              the launcher and unwrapped client separately. Linux also checks
              the payload and icons, so keep all four names on Linux.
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
              Try patched Phoenix without a mod with this command.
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
              the Phoenix packages above and <code>discord</code>.
              On macOS, if the two apps use the same release channel, they
              share a bundle ID. Links can open the wrong app. Pick another
              Electron branch or disable installation for one client.
            </p>
          </details>
        </div>
        <CodeBlock code={phoenixExample} label="Discord Phoenix" wrap />
      </div>

      <h4 class={subheadingClass}>Choose a mod</h4>
      <p class={paragraphClass}>
        Uncomment the <a class={linkClass} href="#sec-sunbird">Sunbird</a>
        settings above. On macOS, also allow <code>"insert-dylib"</code>.
        Rebuild and reopen Phoenix. Browse plugins in
        <strong>User Settings → Sunbird Settings</strong>.
      </p>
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
            These keys override typed values. Leave both the raw settings
            and <code>config.plugins.equicordPhoenix</code> unset to
            keep in-app changes across rebuilds.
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

    <Guide id="sec-sunbird">
      <SunbirdFeature />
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
      <details class="mt-5">
        <summary class="cursor-pointer font-medium text-accent">Bundle a theme and a local plugin</summary>
        <p class={paragraphClass}>
          Place the two files beside your module and add these lines
          inside <code>programs.nixcord</code>. Use the plugin’s actual
          ID in both places. A local bundle wins over a catalog plugin
          with the same ID. Remove any copy installed in the app first.
        </p>
        <CodeBlock
          code={`discord.phoenix.sunbird = {
  userPlugins.my-plugin = ./my-plugin.js;
  themes.dusk = ./dusk.theme.css;
};
config.plugins.sunbird = {
  my-plugin.enable = true;
  desktop-themes = {
    enable = true;
    theme = "file:dusk.theme.css";
  };
};`}
          label="Local Sunbird files"
          wrap
        />
        <p class={paragraphClass}>
          Removing a theme from Nix leaves the copy in the Sunbird
          themes folder. Setting theme parameters replaces the app’s
          <code>themes.json</code> on activation.
        </p>
      </details>
      <div class="mt-4 flex flex-wrap gap-x-6 text-sm font-medium">
        <a class={linkClass} href="#sec-converter">Convert <code>plugins.json</code></a>
      </div>
    </Guide>

    <Guide id="sec-vesktop">
      <div class={exampleClass}>
        <div>
          <p class={paragraphClass}>
            Use Vesktop for Vencord or Equibop for Equicord. Either can
            run on its own. After
            <a class={linkClass} href="#getting-started">importing the module</a>,
            replace the Electron block with the client you want. Keep
            <code>user</code> on NixOS and nix-darwin.
          </p>
          <p class={paragraphClass}>
            This example sends Vesktop to the tray when minimized. Hover
            over a message with an attachment to find HideMedia’s button.
            For Equibop on Linux, replace <code>vesktop</code> with
            <code>equibop</code>. Equibop has no default package on macOS.
          </p>
        </div>
        <CodeBlock code={vesktopExample} label="Vesktop with Vencord" wrap />
      </div>
      <h4 class={subheadingClass}>Keep client preferences separate</h4>
      <p class={paragraphClass}>
        The client reads <code>settings</code> for window and tray preferences.
        Leave <code>settings</code> and <code>state</code> empty to let the
        app manage those files. When you declare either one, activation
        replaces that file. Nixcord also reapplies the mod settings.
      </p>
      <p class={paragraphClass}>
        When you run multiple clients, start with shared plugin options.
        To turn off HideMedia just in Vesktop, put this override inside
        <code>programs.nixcord</code>. Use <code>equibopConfig</code> for
        Equibop. Client overrides take precedence over <code>extraConfig</code>,
        which takes precedence over <code>config</code>.
      </p>
      <CodeBlock code="vesktopConfig.plugins.hideMedia.enable = false;" compact wrap />
    </Guide>

    <Guide id="sec-dorion">
      <div class={exampleClass}>
        <div>
          <p class={paragraphClass}>
            <a class={linkClass} href="https://spikehd.dev/projects/dorion/">Dorion</a>
            runs the web version of Discord. Keep your
            <a class={linkClass} href="#getting-started">module import</a>
            and replace the Electron example. Keep <code>user</code> for
            system modules.
          </p>
          <p class={paragraphClass}>
            Dorion’s <a class={linkClass} href="#opt-programs.nixcord.dorion.clientMods">default mods</a>
            are Shelter and Vencord. Here Dorion draws the native title bar
            and sets zoom to 125%. Vencord adds a button to hide media on
            individual messages. Choose plugins that work in the browser.
          </p>
        </div>
        <CodeBlock code={dorionExample} label="Dorion with Vencord" wrap />
      </div>
      <p class={paragraphClass}>
        Use <code>dorion.profile</code> to choose the profile that receives
        the settings. Nixcord converts option names like
        <code>useNativeTitlebar</code> to <code>use_native_titlebar</code>
        in <code>config.json</code>. For an option missing from the
        reference, put its native key in <code>dorion.extraSettings</code>.
        These keys override the generated values.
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

    <Guide id="sec-goofcord">
      <div class={exampleClass}>
        <div>
          <p class={paragraphClass}>
            <a class={linkClass} href="https://redirect.github.com/Milkshiift/GoofCord">GoofCord</a>
            uses Vencord by default. Set
            <code>goofcord.clientMod = "equicord"</code> to bundle Equicord
            with your plugin settings.
          </p>
          <p class={paragraphClass}>
            Put window preferences in <code>goofcord.settings</code> and
            plugin overrides in <code>goofcordConfig.plugins</code>.
            For additional CSS or scripts, use
            <a class={linkClass} href="#opt-programs.nixcord.goofcord.extraAssets">extraAssets</a>.
            A Nix path gets copied to the store. A quoted absolute path
            points at the live file. Managed assets take precedence.
          </p>
          <p class={noteClass}>Nixcord adds Apple silicon macOS support to the Nixpkgs package.</p>
        </div>
        <CodeBlock code={goofcordExample} label="GoofCord" wrap />
      </div>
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
          from your evaluated configuration. For a standalone Home Manager
          flake with a configuration named <code>alice</code>, run the
          command below from the flake directory. Replace <code>alice</code>
          with your configuration name.
          <CodeBlock
            code="nix build --no-link --print-out-paths .#homeConfigurations.alice.config.programs.nixcord.browser.finalPackage"
            language="shell"
            wrap
          />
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

    <Guide id="sec-user-plugins">
      <div class={exampleClass}>
        <div>
          <ol class={stepsClass}>
            <li>
              Start with a Vencord or Equicord build. Pick one source
              format from the example and remove the other placeholders.
              Only bundle code you trust.
            </li>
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
  </div>
</section>
