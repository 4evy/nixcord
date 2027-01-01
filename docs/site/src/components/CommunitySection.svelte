<script lang="ts">
import { linkClass, paragraphClass, topSectionClass } from '../classes';
import ParserWalkthrough from './ParserWalkthrough.svelte';
</script>

<section class={topSectionClass} aria-labelledby="sec-community">
  <h2 id="sec-community" class="mb-4">Community</h2>

  <section class="mt-6" aria-labelledby="reporting-issues">
    <h3 id="reporting-issues" class="mb-3 text-[21px]/snug font-semibold tracking-tight">Report a problem</h3>
    <p class={paragraphClass}>
      Search the
      <a class={linkClass} href="https://redirect.github.com/4evy/nixcord/issues">issue tracker</a>
      for your error or client. For a new issue, include the following.
    </p>
    <ul class="list-disc space-y-1 pl-5 marker:text-muted">
      <li>The smallest configuration that reproduces the problem</li>
      <li>Your operating system, architecture, and Nixcord revision</li>
      <li>What you expected and what happened</li>
      <li>The full error output with tokens and private data removed</li>
    </ul>
  </section>

  <section class="mt-8" aria-labelledby="contributing">
    <h3 id="contributing" class="mb-3 text-[21px]/snug font-semibold tracking-tight">Contribute</h3>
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
