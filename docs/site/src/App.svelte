<script lang="ts">
import ArrowLeftRight from '@lucide/svelte/icons/arrow-left-right';
import ArrowRight from '@lucide/svelte/icons/arrow-right';
import { ModeWatcher } from 'mode-watcher';
import CommunitySection from './components/CommunitySection.svelte';
import IntroductionSection from './components/IntroductionSection.svelte';
import ManualNav from './components/ManualNav.svelte';
import ModuleStack from './components/ModuleStack.svelte';
import OptionsReference from './components/options/Reference.svelte';
import SettingsConverter from './components/SettingsConverter.svelte';
import SunbirdFeature from './components/SunbirdFeature.svelte';
</script>

<ModeWatcher defaultMode="system" themeColors={{ light: '#ffffff', dark: '#101116' }} />

<div class="lg:grid lg:grid-cols-[clamp(258px,17vw,310px)_minmax(0,1fr)]">
  <a
    class="fixed -top-24 left-4 z-60 rounded-md bg-page px-5 py-3 text-accent focus:top-3 focus-visible:outline-2 focus-visible:outline-accent"
    href="#content"
    >Skip to main content</a
  >
  <ManualNav />
  <main
    id="content"
    class="@container mx-auto w-full max-w-[1360px] min-w-0 px-4 pt-4 pb-20 text-[15px]/[1.7] sm:px-7 sm:pt-7 lg:px-[clamp(32px,4vw,80px)] lg:pt-9 2xl:pt-12 [&_[id]]:scroll-mt-20 lg:[&_[id]]:scroll-mt-8 [&_:not(pre)>code]:wrap-anywhere [&_:is(a,button,summary)]:focus-visible:outline-2 [&_:is(a,button,summary)]:focus-visible:outline-offset-3 [&_:is(a,button,summary)]:focus-visible:outline-accent"
    tabindex="-1"
  >
    <header
      id="nixcord-manual"
      class="relative pt-2 pb-7 @min-[42rem]:pt-0 @min-[42rem]:pb-9"
    >
      <ModuleStack />
      <h1 class="text-[clamp(28px,4.75cqi,50px)] leading-[1.08] font-bold tracking-[-0.045em]">
        Discord, <span class="text-accent @min-[42rem]:block @max-[27rem]:block">configured with Nix</span>
      </h1>
      <p class="mt-3 max-w-[46ch] text-[15px]/6 text-balance text-muted @min-[42rem]:max-w-[61%] @min-[45rem]:text-base/6 @min-[54rem]:max-w-[44ch]">
        Manage clients, plugins, and themes with Home Manager, Hjem, NixOS, or
        nix-darwin.
      </p>
      <nav
        class="mt-5 flex flex-wrap gap-2 text-[13px] font-semibold @min-[24rem]:gap-2.5 @min-[24rem]:text-sm @max-[24rem]:[&_svg]:hidden"
        aria-label="Quick links"
      >
        <a
          class="inline-flex min-h-11 items-center gap-2 rounded-lg bg-[#515fe5] px-3 text-white shadow-sm hover:bg-[#4450c9] @min-[24rem]:px-4"
          href="#getting-started"
          >Install Nixcord <ArrowRight size={16} aria-hidden="true" /></a
        >
        <a
          class="inline-flex min-h-11 items-center gap-2 rounded-lg border border-line px-3 hover:bg-panel @min-[24rem]:px-4"
          href="#sec-converter"
          ><ArrowLeftRight size={16} aria-hidden="true" /> Convert settings</a
        >
      </nav>
    </header>
    <SunbirdFeature />
    <OptionsReference />
    <SettingsConverter />
    <IntroductionSection />
    <CommunitySection />
  </main>
</div>
<style>
@import "tailwindcss";
@custom-variant dark (&:where(.dark, .dark *));

@theme {
  --color-page: light-dark(#fff, #101116);
  --color-panel: light-dark(#f7f8fc, #191b23);
  --color-sidebar: light-dark(#f8f9fc, #14151c);
  --color-ink: light-dark(#191b2a, #f1f2fa);
  --color-muted: light-dark(#596176, #acb1c3);
  --color-line: light-dark(#e1e4ec, #2c2e3a);
  --color-accent: light-dark(#4854d9, #a4acff);
  --color-selected: light-dark(#e9ecff, #272c4b);
  --color-on-accent: light-dark(#fff, #101116);
}
</style>
