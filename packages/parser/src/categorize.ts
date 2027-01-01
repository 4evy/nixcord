import type { ParsedPluginsResult, PluginConfig } from '@nixcord/domain';
import { Equal, Record, Result } from 'effect';
import { SOURCE_PROFILES } from './profiles.js';

const PLUGIN_RENAME_MAP: Record<string, string> = { oneko: 'CursorBuddy' };
const CLIENT_SPECIFIC_PLUGINS = new Set(
  Object.values(SOURCE_PROFILES).flatMap((profile) => profile.clientSpecificPlugins)
);

const collectPluginSurface = (config: PluginConfig): readonly string[] => {
  const entries: string[] = [];
  const collect = (settings: PluginConfig['settings'], parentPath = '') => {
    for (const [key, setting] of Object.entries(settings)) {
      const name = setting.name ?? key;
      const path = parentPath ? `${parentPath}.${name}` : name;
      if ('settings' in setting) {
        collect(setting.settings, path);
      } else {
        const type =
          setting.type.kind === 'enum'
            ? { kind: setting.type.kind, values: setting.type.values }
            : setting.type;
        entries.push(`${path}:${JSON.stringify(type)}`);
      }
    }
  };
  collect(config.settings);
  for (const [group, names] of Object.entries(config.uiElements ?? {})) {
    if (names && names.length > 0)
      entries.push(`uiElements.${group}:${JSON.stringify(names.toSorted())}`);
  }
  return entries.sort();
};

export interface CategorizedPlugins {
  readonly generic: Readonly<Record<string, PluginConfig>>;
  readonly vencordOnly: Readonly<Record<string, PluginConfig>>;
  readonly equicordOnly: Readonly<Record<string, PluginConfig>>;
}

export function categorizePlugins(
  vencordResult: Readonly<ParsedPluginsResult>,
  equicordResult?: Readonly<ParsedPluginsResult>
): CategorizedPlugins {
  const vencordPlugins = vencordResult.vencordPlugins;
  const equicordSharedPlugins = equicordResult?.vencordPlugins ?? {};
  const equicordOnlyPlugins = equicordResult?.equicordPlugins ?? {};

  const equicordDirectoryMap = new Map(
    Object.entries(equicordSharedPlugins).flatMap(([name, config]) =>
      config.directoryName === undefined ? [] : [[config.directoryName.toLowerCase(), name]]
    )
  );

  const getEquicordConfig = (name: string, config: PluginConfig): PluginConfig | undefined => {
    const existing = equicordSharedPlugins[name];
    if (existing) return existing;
    const renamed = PLUGIN_RENAME_MAP[name];
    if (renamed) return equicordOnlyPlugins[renamed] ?? equicordSharedPlugins[renamed];
    if (config.directoryName === undefined) return undefined;
    const match = equicordDirectoryMap.get(config.directoryName.toLowerCase());
    return match ? equicordSharedPlugins[match] : undefined;
  };

  const matched = new Set<string>();
  const modified = new Set<string>();
  const [generic, vencordOnly] = Record.partition(vencordPlugins, (config, name) => {
    const equicord = getEquicordConfig(name, config);
    if (
      equicord &&
      !CLIENT_SPECIFIC_PLUGINS.has(config.name) &&
      !equicord.isModified &&
      Equal.equals(collectPluginSurface(config), collectPluginSurface(equicord))
    ) {
      matched.add(equicord.name);
      return Result.succeed(equicord);
    }
    if (equicord && equicordSharedPlugins[equicord.name] !== undefined) modified.add(equicord.name);
    return Result.fail(config);
  });

  const filteredEquicordOnly = Record.filter(
    equicordOnlyPlugins,
    (_, name) => !matched.has(name) && !modified.has(name)
  );
  const modifiedSharedPlugins = Record.filter(equicordSharedPlugins, (_, name) =>
    modified.has(name)
  );

  // Include Equicord's ordinary plugins with no Vencord counterpart;
  // the Vencord loop above cannot discover them
  const renamedEquicordTargets = new Set(Object.values(PLUGIN_RENAME_MAP));
  const equicordSharedExtras = Record.filter(
    equicordSharedPlugins,
    (_, name) =>
      vencordPlugins[name] === undefined &&
      !matched.has(name) &&
      !modified.has(name) &&
      !renamedEquicordTargets.has(name)
  );

  return {
    generic,
    vencordOnly,
    equicordOnly: {
      ...filteredEquicordOnly,
      ...modifiedSharedPlugins,
      ...equicordSharedExtras,
    },
  };
}
