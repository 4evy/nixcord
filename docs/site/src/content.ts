import ArrowLeftRight from '@lucide/svelte/icons/arrow-left-right';
import Blocks from '@lucide/svelte/icons/blocks';
import Bug from '@lucide/svelte/icons/bug';
import GitPullRequest from '@lucide/svelte/icons/git-pull-request';
import Globe from '@lucide/svelte/icons/globe';
import House from '@lucide/svelte/icons/house';
import ListChecks from '@lucide/svelte/icons/list-checks';
import Moon from '@lucide/svelte/icons/moon';
import PackageOpen from '@lucide/svelte/icons/package-open';
import SlidersHorizontal from '@lucide/svelte/icons/sliders-horizontal';
import SwatchBook from '@lucide/svelte/icons/swatch-book';
import Terminal from '@lucide/svelte/icons/terminal';
import browserExample from './examples/browser.nix?raw';
import configurationExample from './examples/configuration.nix?raw';
import darwinExample from './examples/darwin.nix?raw';
import flakeExample from './examples/flake.nix?raw';
import goofcordExample from './examples/goofcord.nix?raw';
import hjemExample from './examples/hjem.nix?raw';
import homeManagerExample from './examples/home-manager.nix?raw';
import legcordExample from './examples/legcord.nix?raw';
import nixosExample from './examples/nixos.nix?raw';
import phoenixExample from './examples/phoenix.nix?raw';
import userPluginsExample from './examples/user-plugins.nix?raw';

declare const __NIXCORD_REVISION__: string;

export const revision = __NIXCORD_REVISION__;

export const introductionToc = [
  { href: '#prerequisites', label: 'Prerequisites', icon: ListChecks },
  { href: '#getting-started', label: 'Install Nixcord', icon: Terminal },
  { href: '#without-flakes', label: 'Without flakes', icon: PackageOpen },
  { href: '#sec-migration', label: 'Migrate your configuration', icon: ArrowLeftRight },
  { href: '#sec-moonlight', label: 'Moonlight for Discord Electron', icon: Moon },
  { href: '#sec-phoenix', label: 'Phoenix, Sunbird and Equicord', icon: 'sunbird' as const },
  { href: '#sec-configuration', label: 'Plugins and themes', icon: SwatchBook },
  { href: '#sec-user-plugins', label: 'Custom plugins', icon: Blocks },
  { href: '#sec-browser', label: 'Browser extensions', icon: Globe },
  { href: '#sec-legcord', label: 'Legcord', icon: 'legcord' as const },
  { href: '#sec-goofcord', label: 'GoofCord', icon: 'goofcord' as const },
  { href: '#sec-dorion', label: 'Dorion setup', icon: 'dorion' as const },
];

const communityToc = [
  { href: '#reporting-issues', label: 'Report a problem', icon: Bug },
  { href: '#contributing', label: 'Contribute', icon: GitPullRequest },
];

export const mainToc = [
  { href: '#nixcord-manual', label: 'Overview', icon: House },
  { href: '#sec-sunbird', label: 'Sunbird', icon: 'sunbird' as const },
  { href: '#sec-options', label: 'Option reference', icon: SlidersHorizontal },
  { href: '#sec-converter', label: 'Convert settings', icon: ArrowLeftRight },
  { href: '#sec-introduction', label: 'Setup and configuration', children: introductionToc },
  { href: '#sec-community', label: 'Community', children: communityToc },
];

export {
  browserExample,
  configurationExample,
  darwinExample,
  flakeExample,
  goofcordExample,
  hjemExample,
  homeManagerExample,
  legcordExample,
  nixosExample,
  phoenixExample,
  userPluginsExample,
};
