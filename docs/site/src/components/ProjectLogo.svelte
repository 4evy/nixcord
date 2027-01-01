<script lang="ts">
import { mode } from 'mode-watcher';
import phoenix from '../discord-phoenix.png';

// Pin the original artwork so a renamed file upstream won't break the docs
const upstream = 'https://raw.githubusercontent.com';
const sunbird = `${upstream}/sunbird-tools/sunbird/849c1fe6f63b9dc3dfa3c90184c3984c1c0d1640/.github/assets`;
const vencord = `${upstream}/Vencord/vencord.dev/919ca92eb032aade886df724f9feb3358c1738ff/public/assets`;
const logos = {
  // The 64px hicolor app icon packaged by pkgs/discord/phoenix/linux
  phoenix: [phoenix],
  electron: [
    `${upstream}/electron/electron/54b8578b4db6f629df14f2ee884235863ef710c8/default_app/icon.png`,
  ],
  vesktop: [
    `${upstream}/Vencord/Vesktop/1fa14377b7ad008a27e6358fb940fb03558b5d83/build/icon.svg`,
  ],
  equibop: [
    `${upstream}/Equicord/Equibop/34dadcfce0c8a8760c959f368edb50bfa74296fb/static/icon.png`,
  ],
  chromium: [
    `${upstream}/chromium/chromium/a79e8762808540b9e7e6b4f326808d5259e05adc/chrome/app/theme/chromium/product_logo_64.png`,
  ],
  sunbird: [`${sunbird}/sunbird-light.svg`, `${sunbird}/sunbird-dark.svg`],
  vencord: [`${vencord}/favicon.png`, `${vencord}/favicon-dark.png`],
  equicord: [
    `${upstream}/Equicord/Equicord/96c4bc842e6a35942754d246ed9f691896ceb21e/browser/icons/icon-128.png`,
  ],
  moonlight: [
    `${upstream}/moonlight-mod/moonlight-mod.github.io/d762f286e14a459c722dcde0e79baf747861204b/public/favicon.png`,
  ],
  legcord: [
    `${upstream}/Legcord/Legcord/d6095250200bbdb5064d55c344acae35283bb927/assets/ac_plug_colored.png`,
  ],
  goofcord: [
    `${upstream}/Milkshiift/GoofCord/657dfd667942b48d711d22cc24d22fd0ec7c68f2/assets/gf_logo.svg`,
  ],
  dorion: [
    `${upstream}/SpikeHD/Dorion/e97914fe7867d194a66bf977576180bb5d687707/src-tauri/icons/128x128.png`,
  ],
} as const;

let { project, size = 18 }: { project: keyof typeof logos; size?: number } = $props();
const files = $derived(logos[project]);
const src = $derived(mode.current === 'dark' ? (files[1] ?? files[0]) : files[0]);
let failed = $state(false);
</script>

<img
  {src}
  referrerpolicy="no-referrer"
  alt=""
  class={[
    'shrink-0 object-contain',
    failed && 'invisible',
    (project === 'equicord' || project === 'equibop') && 'dark:invert',
    project === 'moonlight' && 'dark:brightness-150',
    project === 'legcord' && 'dark:brightness-125 dark:contrast-50 dark:saturate-150',
  ]}
  onerror={() => (failed = true)}
  onload={() => (failed = false)}
  width={size}
  height={size}
>
