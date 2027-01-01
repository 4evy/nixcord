import sunbirdCatalog from '../../../pkgs/sunbird/plugins/catalog.json';
import { quoteAttrName } from './converter';
import type {
  OptionCategory,
  OptionEntry,
  OptionHashTarget,
  OptionReferenceSearchState,
  OptionSection,
  OptionSectionItem,
  PluginOptionGroup,
  RawOption,
} from './types';

const emptyText = 'Not specified';
const pluginOptionPrefix = 'programs.nixcord.config.plugins.';
export const sunbirdPluginPrefix = `${pluginOptionPrefix}sunbird`;
const sunbirdPrefix = `${sunbirdPluginPrefix}.`;
const moonlightPrefix = `${pluginOptionPrefix}moonlight.`;
const equicordPhoenixPrefix = `${pluginOptionPrefix}equicordPhoenix.`;

const optionCategoryOrder: OptionCategory[] = [
  'core',
  'shared',
  'vencord',
  'equicord',
  'moonlight',
  'sunbird',
  'equicord-phoenix',
];

const optionCategoryMetadata: Record<
  OptionCategory,
  Pick<OptionSection, 'description' | 'id' | 'title'>
> = {
  core: {
    description: 'Packages, themes, and module settings',
    id: 'options-core',
    title: 'Clients and configuration',
  },
  shared: {
    description: 'Vencord and Equicord',
    id: 'options-shared',
    title: 'Shared plugins',
  },
  vencord: {
    description: 'Vencord only',
    id: 'options-vencord',
    title: 'Vencord plugins',
  },
  equicord: {
    description: 'Equicord only',
    id: 'options-equicord',
    title: 'Equicord plugins',
  },
  moonlight: {
    description: 'Core and registry extensions for Discord Electron',
    id: 'options-moonlight',
    title: 'Moonlight plugins',
  },
  sunbird: {
    description: 'Discord Phoenix on Linux and macOS unless noted',
    id: 'options-sunbird',
    title: 'Sunbird plugins',
  },
  'equicord-phoenix': {
    description: 'Equicord-2 on x86-64 Linux and Apple silicon macOS',
    id: 'options-equicord-phoenix',
    title: 'Equicord Phoenix plugins',
  },
};

export function stringifyDocValue(value: unknown): string {
  if (value == null) return emptyText;
  if (typeof value === 'string') return normalizeWhitespace(value);
  if (typeof value === 'number' || typeof value === 'boolean') return String(value);

  if (typeof value === 'object') {
    const maybeLiteral = value as { text?: unknown };
    if (typeof maybeLiteral.text === 'string') {
      return normalizeWhitespace(maybeLiteral.text);
    }
  }

  return normalizeWhitespace(JSON.stringify(value, null, 2));
}

function platformLabel(platform: string): string {
  const [os, arch] = platform.split('-');
  const label = os === 'linux' ? 'Linux' : os === 'macos' ? 'macOS' : os;
  if (!arch) return label;
  const cpu = arch === 'aarch64' || arch === 'arm64' ? 'ARM64' : arch.replace('_', '-');
  return `${label} ${cpu}`;
}

const sunbirdPlugins = new Map<
  string,
  NonNullable<OptionEntry['sunbird']> & { searchText: string }
>(
  Object.entries(sunbirdCatalog.plugins).map(([id, plugin]) => {
    const source =
      'registry' in plugin
        ? `Registry ${plugin.registry.version}`
        : `Sunbird ${sunbirdCatalog.version}`;
    const bundle = `${plugin.format.toUpperCase()} · ${source}`;
    const platforms: string[] = plugin.platforms;
    const badge = platforms.includes('desktop') ? '' : platforms.map(platformLabel).join(', ');
    const description = normalizeWhitespace(plugin.description);
    const searchText = [
      id.replace(/[-_]/g, ''),
      description,
      bundle,
      badge || 'desktop Linux macOS',
      ...platforms,
    ].join(' ');
    return [`${sunbirdPrefix}${quoteAttrName(id)}`, { id, badge, bundle, description, searchText }];
  })
);

export const sunbirdPluginCount = sunbirdPlugins.size;

export function prepareOptions(raw: Record<string, RawOption>): OptionEntry[] {
  return Object.entries(raw)
    .map(([name, option]) => {
      const description = stringifyDocValue(option.description);
      const type = option.type ?? '';
      const category = getOptionCategory(name, option);
      const plugin =
        category === 'sunbird' ? sunbirdPlugins.get(getPluginRoot(name) ?? '') : undefined;
      const searchText = `${name} ${type} ${description}`;

      return {
        ...option,
        category,
        name,
        sunbird: name.endsWith('.enable') ? plugin : undefined,
        searchText: (plugin ? `${searchText} ${plugin.searchText}` : searchText).toLowerCase(),
      };
    })
    .sort((left, right) => left.name.localeCompare(right.name));
}

export function filterAndGroupOptions(
  options: OptionEntry[],
  state: OptionReferenceSearchState
): OptionSection[] {
  const matches = optionMatcher(state.query);
  const byCategory = Object.groupBy(options, (option) => option.category);

  return optionCategoryOrder
    .filter((category) => state.category === 'all' || category === state.category)
    .map((category) => {
      const section = optionCategoryMetadata[category];
      const categoryOptions = byCategory[category] ?? [];
      const matchingOptions = matches ? categoryOptions.filter(matches) : categoryOptions;

      return {
        ...section,
        category,
        items: groupSectionOptions(matchingOptions, categoryOptions),
        optionCount: matchingOptions.length,
        totalOptionCount: categoryOptions.length,
      };
    });
}

function optionMatcher(query: string) {
  const text = normalizeWhitespace(query).toLowerCase();
  if (!text) return null;
  const terms = text.includes(' ') ? text.split(' ') : null;

  // Match namespaced plugin names, settings and other terms in any order
  return (option: OptionEntry) =>
    terms &&
    (option.category === 'moonlight' ||
      option.category === 'sunbird' ||
      option.category === 'equicord-phoenix')
      ? terms.every((term) => option.searchText.includes(term))
      : option.searchText.includes(text);
}

export function matchesOptionQuery(option: OptionEntry, query: string): boolean {
  return optionMatcher(query)?.(option) ?? true;
}

export function parseOptionSearchState(search: string): OptionReferenceSearchState {
  const params = new URLSearchParams(search);
  const category = params.get('category');

  return {
    category: isOptionCategory(category) ? category : 'all',
    query: normalizeWhitespace(params.get('q') ?? ''),
  };
}

export function serializeOptionSearchState(
  search: string,
  state: OptionReferenceSearchState
): string {
  const params = new URLSearchParams(search);
  const query = normalizeWhitespace(state.query);

  if (query) params.set('q', query);
  else params.delete('q');

  if (state.category === 'all') params.delete('category');
  else params.set('category', state.category);

  const serialized = params.toString();
  return serialized ? `?${serialized}` : '';
}

export function resolveOptionHashTarget(
  options: OptionEntry[],
  hash: string
): OptionHashTarget | null {
  if (!hash.startsWith('#opt-')) return null;

  const targetName = decodeURIComponent(hash.slice('#opt-'.length));
  const exactOption = options.find((option) => option.name === targetName);

  if (exactOption) {
    return {
      category: exactOption.category,
      optionName: exactOption.name,
      pluginName: getPluginRoot(exactOption.name) ?? undefined,
    };
  }

  const pluginOption = options.find((option) => getPluginRoot(option.name) === targetName);
  if (!pluginOption) return null;

  return {
    category: pluginOption.category,
    pluginName: targetName,
  };
}

export function categoryFromSectionHash(hash: string): OptionCategory | null {
  const sectionId = hash.startsWith('#') ? hash.slice(1) : hash;
  const category = optionCategoryOrder.find(
    (candidate) => optionCategoryMetadata[candidate].id === sectionId
  );
  return category ?? null;
}

export async function loadOptions(): Promise<OptionEntry[]> {
  const response = await fetch(`${import.meta.env.BASE_URL}options.json`);

  if (!response.ok) {
    throw new Error(`Could not load options.json (${response.status})`);
  }

  const raw = (await response.json()) as Record<string, RawOption>;
  return prepareOptions(raw);
}

function normalizeWhitespace(value: string): string {
  return value.replace(/\s+/g, ' ').trim();
}

function getOptionCategory(name: string, option: RawOption): OptionCategory {
  if (name.startsWith(moonlightPrefix)) return 'moonlight';
  if (name.startsWith(sunbirdPrefix)) return 'sunbird';
  if (name.startsWith(equicordPhoenixPrefix)) return 'equicord-phoenix';

  for (const category of ['shared', 'vencord', 'equicord'] as const) {
    if (
      option.declarations?.some((declaration) => declaration.name === `${category} plugin option`)
    ) {
      return category;
    }
  }

  return 'core';
}

function groupSectionOptions(
  options: OptionEntry[],
  totalOptions: OptionEntry[]
): OptionSectionItem[] {
  const pluginGroups = Map.groupBy(options, (option) => getPluginRoot(option.name));
  const totalPluginGroups =
    options === totalOptions
      ? pluginGroups
      : Map.groupBy(totalOptions, (option) => getPluginRoot(option.name));
  const coreOptions: OptionSectionItem[] = (pluginGroups.get(null) ?? []).map((option) => ({
    kind: 'option',
    option,
  }));

  const groupedPlugins: OptionSectionItem[] = Array.from(pluginGroups).flatMap<OptionSectionItem>(
    ([name, groupOptions]) => {
      if (name === null) return [];
      const sortedOptions = groupOptions.sort((left, right) =>
        comparePluginOptions(name, left, right)
      );

      const all = totalPluginGroups.get(name) ?? sortedOptions;
      const enable = all.find((option) => option.name === `${name}.enable`);
      const description = enable
        ? stringifyDocValue(enable.description)
            .replace(/^Whether to enable /, '')
            .replace(
              / \((?:Shared between Vencord and Equicord|Equicord-only|Vencord-only)\)\.$/,
              ''
            )
        : '';

      return [
        {
          group: {
            description: enable?.sunbird?.description ?? description,
            enable,
            category: sortedOptions[0]?.category ?? 'core',
            name,
            optionCount: sortedOptions.length,
            options: sortedOptions,
            totalOptionCount: all.length,
          } satisfies PluginOptionGroup,
          kind: 'plugin',
        },
      ];
    }
  );

  return [...coreOptions, ...groupedPlugins].sort((left, right) =>
    getSectionItemName(left).localeCompare(getSectionItemName(right))
  );
}

export function getPluginOptionLabel(pluginName: string, optionName: string): string {
  return optionName.startsWith(`${pluginName}.`)
    ? optionName.slice(pluginName.length + 1)
    : optionName;
}

export function getPluginRoot(optionName: string): string | null {
  let prefix: string;
  if (optionName.startsWith(sunbirdPrefix)) prefix = sunbirdPrefix;
  else if (optionName.startsWith(moonlightPrefix)) prefix = moonlightPrefix;
  else if (optionName.startsWith(equicordPhoenixPrefix)) prefix = equicordPhoenixPrefix;
  else if (optionName.startsWith(pluginOptionPrefix)) prefix = pluginOptionPrefix;
  else return null;

  const end = optionName.indexOf('.', prefix.length);
  return end === -1 ? null : optionName.slice(0, end);
}

function getSectionItemName(item: OptionSectionItem): string {
  return item.kind === 'plugin' ? item.group.name : item.option.name;
}

function comparePluginOptions(pluginName: string, left: OptionEntry, right: OptionEntry): number {
  const leftLabel = getPluginOptionLabel(pluginName, left.name);
  const rightLabel = getPluginOptionLabel(pluginName, right.name);
  const leftRank = getPluginOptionRank(leftLabel);
  const rightRank = getPluginOptionRank(rightLabel);

  if (leftRank !== rightRank) return leftRank - rightRank;
  return leftLabel.localeCompare(rightLabel);
}

function getPluginOptionRank(label: string): number {
  return label === 'enable' || label === 'enabled' ? 0 : 1;
}

function isOptionCategory(value: string | null): value is OptionCategory {
  return value != null && optionCategoryOrder.includes(value as OptionCategory);
}
