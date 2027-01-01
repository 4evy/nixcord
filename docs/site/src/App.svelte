<script lang="ts">
import { ModeWatcher } from 'mode-watcher';
import CommunitySection from './components/CommunitySection.svelte';
import IntroductionSection from './components/IntroductionSection.svelte';
import ManualNav from './components/ManualNav.svelte';
import Cover from './components/Cover.svelte';
import OptionsReference from './components/options/Reference.svelte';
import SettingsConverter from './components/SettingsConverter.svelte';
</script>

<ModeWatcher defaultMode="system" themeColors={{ light: '#fbfcff', dark: '#11121b' }} />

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
    <Cover />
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
  --color-page: light-dark(#fbfcff, #11121b);
  --color-panel: light-dark(#f2f5ff, #1c1e30);
  --color-sidebar: light-dark(#f0f3ff, #161827);
  --color-ink: light-dark(#171a33, #fafaff);
  --color-muted: light-dark(#555e79, #b8b9d0);
  --color-line: light-dark(#d2d9ef, #343851);
  --color-brand: #5865f2;
  --color-accent: light-dark(#4854d8, #a9b2ff);
  --color-selected: light-dark(#e1e6ff, #30345d);
  --color-on-accent: light-dark(#fff, #11121b);
  --color-literal: light-dark(#7042ab, #c7a8ff);
  --color-string: light-dark(#096a75, #81e2db);
}

:global(main h2) {
  font: bold clamp(1.7rem, 3.6cqi, 2.4rem)/1.1 Georgia, serif;
  letter-spacing: -.045em;
}

:global(::selection) {
  background: var(--color-accent);
  color: var(--color-on-accent);
}
</style>
