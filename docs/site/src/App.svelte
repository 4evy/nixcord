<script lang="ts">
import { ModeWatcher } from 'mode-watcher';
import CommunitySection from './components/CommunitySection.svelte';
import IntroductionSection from './components/IntroductionSection.svelte';
import ManualNav from './components/ManualNav.svelte';
import Cover from './components/Cover.svelte';
import OptionsReference from './components/options/Reference.svelte';
import SettingsConverter from './components/SettingsConverter.svelte';

let pageHeight = $state(0);
</script>

<ModeWatcher defaultMode="system" themeColors={{ light: '#fbfcff', dark: '#11121b' }} />

<div bind:offsetHeight={pageHeight} class="lg:grid lg:grid-cols-[clamp(258px,17vw,310px)_minmax(0,1fr)]">
  <a
    class="fixed -top-24 left-4 z-60 rounded-md bg-page px-5 py-3 text-accent focus:top-3"
    href="#content"
    >Skip to main content</a
  >
  <ManualNav {pageHeight} />
  <main
    id="content"
    class="@container mx-auto w-full max-w-[1360px] min-w-0 scroll-mt-15 px-4 pt-4 pb-20 text-[15px]/[1.7] sm:px-7 sm:pt-7 lg:px-[clamp(32px,4vw,80px)] lg:pt-9 2xl:pt-12"
    tabindex="-1"
  >
    <Cover />
    <OptionsReference />
    <SettingsConverter />
    <IntroductionSection />
    <CommunitySection />
  </main>
</div>
