<svg
  aria-hidden="true"
  class="pointer-events-none absolute top-1/2 right-0 hidden w-[36%] max-w-96 -translate-y-1/2 text-accent @min-[42rem]:block"
  viewBox="0 0 360 200"
  fill="none"
>
  <defs>
    <pattern id="grid" width="56" height="32" patternUnits="userSpaceOnUse">
      <path d="M0 0 56 32M56 0 0 32" stroke="currentColor" stroke-opacity=".22" stroke-width=".8" />
    </pattern>
    <radialGradient id="fade">
      <stop offset=".45" stop-color="white" />
      <stop offset="1" stop-color="white" stop-opacity="0" />
    </radialGradient>
    <mask id="edges">
      <rect width="360" height="200" fill="url(#fade)" />
    </mask>
    <linearGradient id="tile" x2=".8" y2="1">
      <stop stop-color="#98afff" />
      <stop offset=".64" stop-color="#5865f2" />
      <stop offset="1" stop-color="#4846ce" />
    </linearGradient>
    <linearGradient id="rim">
      <stop stop-color="#5664de" />
      <stop offset=".5" stop-color="#4446c6" />
      <stop offset=".52" stop-color="#3437aa" />
      <stop offset="1" stop-color="#5356da" />
    </linearGradient>
    <path id="layer" d="M-78-7-12-45Q0-52 12-45L78-7Q90 0 78 7L12 45Q0 52-12 45L-78 7Q-90 0-78-7Z" />
  </defs>
  <g mask="url(#edges)">
    <rect width="360" height="200" fill="url(#grid)" />
    <path d="M0 32 280 192M0 160 280 0M112 192 360 50" stroke="currentColor" stroke-opacity=".45" />
  </g>
  <g fill="currentColor">
    <circle cx="56" cy="64" r="3" />
    <circle cx="84" cy="112" r="2" />
    <circle cx="280" cy="96" r="3" />
    <path d="m274 144 6-4 6 4-6 4zM50 128l6-4 6 4-6 4z" />
  </g>
  <g transform="translate(182 62)">
    <use href="#layer" y="78" fill="currentColor" opacity=".16" style="filter:blur(8px)" />
    {#each [66, 34] as y}
      <use href="#layer" y={y + 5} fill="currentColor" opacity=".4" />
      <use href="#layer" {y} fill="var(--color-selected)" fill-opacity=".92" stroke="#99a4ff" />
    {/each}
    <use href="#layer" y="8" fill="url(#rim)" />
    <path d="M-84 0H84V8H-84Z" fill="url(#rim)" />
    <use href="#layer" fill="url(#tile)" stroke="#a3b2ff" />
    <image
      href={`${import.meta.env.BASE_URL}nixcord-logo.svg`}
      x="-50" y="-50" width="100" height="100"
      transform="scale(1 .65)"
      style="filter:brightness(0) invert(1)"
    />
  </g>
</svg>
