<script lang="ts">
import { linkClass, paragraphClass, topSectionClass } from '../classes';
import ParserWalkthrough from './ParserWalkthrough.svelte';
import TitlePage from './TitlePage.svelte';
</script>

<section class={topSectionClass} aria-labelledby="sec-community">
  <TitlePage id="sec-community" title="Community" level={2} />

  <section class="mt-6" aria-labelledby="reporting-issues">
    <TitlePage id="reporting-issues" title="Report a problem" level={3} />
    <p class={paragraphClass}>
      Search the
      <a class={linkClass} href="https://redirect.github.com/4evy/nixcord/issues">issue tracker</a>
      for your error or client. For a new issue, include the following.
    </p>
    <ul class="max-w-[66ch] list-disc space-y-1 pl-5 marker:text-muted">
      <li>The smallest configuration that reproduces the problem</li>
      <li>Your operating system, architecture, and Nixcord revision</li>
      <li>What you expected and what happened</li>
      <li>The full error output with tokens and private data removed</li>
    </ul>
  </section>

  <section class="mt-8" aria-labelledby="contributing">
    <TitlePage id="contributing" title="Contribute" level={3} />
    <p class={paragraphClass}>
      In your pull request, explain the problem, your fix, and how you
      checked it. For parser fixes, link the upstream plugin and identify
      the affected option. Edit the extraction code and leave the generated
      JSON untouched.
    </p>
    <p class={paragraphClass}>
      Build the manual with <code>nix build .#docs</code> or just the
      option data with <code>nix build .#docs-json</code>.
    </p>
    <details data-guide class="mt-4 border-y border-line">
      <summary class="cursor-pointer py-4 font-medium text-accent">
        Parser walkthrough for IgnoreActivities
      </summary>
      <ParserWalkthrough />
    </details>
  </section>
</section>
