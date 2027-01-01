import ArrowLeftRight from '@lucide/svelte/icons/arrow-left-right';
import Bug from '@lucide/svelte/icons/bug';
import Database from '@lucide/svelte/icons/database';
import GitPullRequest from '@lucide/svelte/icons/git-pull-request';
import House from '@lucide/svelte/icons/house';
import PackageOpen from '@lucide/svelte/icons/package-open';
import Puzzle from '@lucide/svelte/icons/puzzle';
import SlidersHorizontal from '@lucide/svelte/icons/sliders-horizontal';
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

const setup = [
  {
    href: '#getting-started',
    label: 'Install Nixcord',
    icon: Terminal,
    description: 'Choose Home Manager, Hjem, NixOS or nix-darwin',
    paths: ['enable', 'user', 'homeDirectory', 'xdgConfigHome'],
  },
  {
    href: '#without-flakes',
    label: 'Without flakes',
    icon: PackageOpen,
    description: 'Pin and update Nixcord with npins',
    paths: [],
  },
  {
    href: '#binary-cache',
    label: 'Binary cache',
    icon: Database,
    description: 'Download prebuilt packages with nix.conf or nix.settings',
    paths: ['useGlobalPkgs'],
  },
  {
    href: '#sec-migration',
    label: 'Migration',
    icon: ArrowLeftRight,
    description: 'Replace retired options when upgrading',
    paths: [],
  },
];

const clients = [
  {
    href: '#sec-configuration',
    label: 'Electron and themes',
    icon: 'electron' as const,
    description: 'Set up Vencord, Equicord, Quick CSS and local themes',
    paths: ['discord.electron', 'config.themes', 'quickCss', 'extraConfig'],
  },
  {
    href: '#sec-moonlight',
    label: 'Moonlight',
    icon: 'moonlight' as const,
    description: 'Bundle extensions for Discord Electron',
    paths: ['config.plugins.moonlight', 'moonlight'],
  },
  {
    href: '#sec-phoenix',
    label: 'Discord Phoenix',
    icon: 'phoenix' as const,
    description: 'Run the native client with Sunbird or Equicord-2',
    paths: ['config.plugins.equicordPhoenix', 'discord.phoenix', 'finalPackage.phoenix'],
  },
  {
    href: '#sec-sunbird',
    label: 'Sunbird',
    icon: 'sunbird' as const,
    description: 'Add a call timer, Ctrl+Enter and native themes',
    paths: ['config.plugins.sunbird', 'discord.phoenix.sunbird'],
  },
  {
    href: '#sec-vesktop',
    label: 'Vesktop and Equibop',
    icon: 'vesktop-equibop' as const,
    description: 'Separate client preferences from plugin settings',
    paths: [
      'vesktop',
      'vesktopConfig',
      'equibop',
      'equibopConfig',
      'finalPackage.vesktop',
      'finalPackage.equibop',
    ],
  },
  {
    href: '#sec-dorion',
    label: 'Dorion',
    icon: 'dorion' as const,
    description: 'Choose a profile and load Vencord on startup',
    paths: ['dorion', 'finalPackage.dorion'],
  },
  {
    href: '#sec-goofcord',
    label: 'GoofCord',
    icon: 'goofcord' as const,
    description: 'Set tray behavior and select a client mod',
    paths: ['goofcord', 'goofcordConfig', 'finalPackage.goofcord'],
  },
  {
    href: '#sec-legcord',
    label: 'Legcord',
    icon: 'legcord' as const,
    description: 'Configure an existing install before switching clients',
    paths: ['legcord', 'finalPackage.legcord'],
  },
  {
    href: '#sec-browser',
    label: 'Browser extensions',
    icon: 'chromium' as const,
    description: 'Load a Chromium extension or import a backup',
    paths: ['browser'],
  },
  {
    href: '#sec-user-plugins',
    label: 'Custom plugins',
    icon: Puzzle,
    description: 'Build plugins from a Git revision or a local path',
    paths: ['userPlugins'],
  },
];

export const introductionToc = [...setup, ...clients];

const communityToc = [
  { href: '#reporting-issues', label: 'Report a problem', icon: Bug },
  { href: '#contributing', label: 'Contribute', icon: GitPullRequest },
];

export const mainToc = [
  { href: '#nixcord-manual', label: 'Overview', icon: House },
  { href: '#sec-options', label: 'Option reference', icon: SlidersHorizontal },
  { href: '#sec-converter', label: 'Convert settings', icon: ArrowLeftRight },
  { href: '#sec-introduction', label: 'Getting started', children: setup },
  { href: '#sec-clients', label: 'Clients and plugins', children: clients },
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

const guideByPath = new Map(
  introductionToc.flatMap((guide) => guide.paths.map((path) => [path, guide] as const))
);

export function guideForOption(name: string) {
  // A specific guide like discord.phoenix.sunbird wins over discord.phoenix
  const parts = name.replace(/^programs\.nixcord\./, '').split('.');
  while (parts.length) {
    const guide = guideByPath.get(parts.join('.'));
    if (guide) return guide;
    parts.pop();
  }
  return clients.find(({ href }) => href === '#sec-configuration')!;
}

export function searchGuides(query: string) {
  const text = query.trim().toLowerCase();
  if (text.length < 2) return [];
  const terms = text.split(/\s+/);
  return introductionToc.filter(({ label, description, paths }) => {
    const searchable = [label, description, ...paths].join(' ').toLowerCase();
    return terms.every((term) => searchable.includes(term));
  });
}
