import type { DeprecatedData, PluginConfig } from '@nixcord/domain';
import { sortedEntries } from '@nixcord/domain';
import { toLegacyNixIdentifier, toNixIdentifier } from './identifier.js';

export interface MigrationRenameJson {
  from: string[];
  to: string[];
  warn: boolean;
}

export interface ClientMigrationRenameJson extends MigrationRenameJson {
  declare: boolean;
}

export interface MigrationsJson {
  renames: MigrationRenameJson[];
  identifierRenames: MigrationRenameJson[];
  removals: string[];
  settingRemovals?: string[][];
  clientRenames?: ClientMigrationRenameJson[];
}

interface SettingNamePair {
  legacy: string;
  current: string;
}

/** Collect leaf setting paths, including each config's "enable" option */
function* settingNamePairs(
  config: Readonly<PluginConfig>,
  legacyPrefix = '',
  currentPrefix = ''
): Generator<SettingNamePair> {
  yield { legacy: `${legacyPrefix}enable`, current: `${currentPrefix}enable` };
  for (const [key, setting] of Object.entries(config.settings)) {
    const name = typeof setting.name === 'string' ? setting.name : key;
    const legacy = legacyPrefix + toLegacyNixIdentifier(name);
    const current = currentPrefix + toNixIdentifier(name);
    if ('settings' in setting) {
      yield* settingNamePairs(setting, `${legacy}.`, `${current}.`);
    } else {
      yield { legacy, current };
    }
  }
}

function mkRenameEntry(
  oldId: string,
  newId: string,
  { legacy, current }: SettingNamePair,
  warn: boolean
): MigrationRenameJson {
  return {
    from: [oldId, ...legacy.split('.')],
    to: [newId, ...current.split('.')],
    warn,
  };
}

function optionPathKey(parts: readonly string[]): string {
  return parts.join('\u0000');
}

function indexSources(sources: Readonly<Record<string, PluginConfig>>[]) {
  // A shared plugin can have different settings in Vencord and Equicord
  const allSettingsByNixName = new Map<string, Set<string>>();
  const candidates = new Map<string, MigrationRenameJson>();
  const pathsBySource = sources.map((source) => {
    const paths = new Set<string>();
    for (const [name, config] of Object.entries(source)) {
      const legacyId = toLegacyNixIdentifier(name);
      const currentId = toNixIdentifier(name);
      const settings = allSettingsByNixName.getOrInsertComputed(currentId, () => new Set<string>());
      for (const pair of settingNamePairs(config)) {
        settings.add(pair.current);
        paths.add(optionPathKey([currentId, ...pair.current.split('.').map(toNixIdentifier)]));

        if (legacyId === currentId && pair.legacy === pair.current) continue;
        const rename = mkRenameEntry(legacyId, currentId, pair, true);
        candidates.set(`${optionPathKey(rename.from)}->${optionPathKey(rename.to)}`, rename);
      }
    }
    return paths;
  });

  const hasOption = (key: string) => pathsBySource.some((paths) => paths.has(key));

  // Check aliases only after all clients' active paths are known
  const identifierRenames = candidates
    .values()
    .filter(({ from, to }) => !hasOption(optionPathKey(from)) && hasOption(optionPathKey(to)))
    .toArray()
    .sort((a, b) => optionPathKey(a.from).localeCompare(optionPathKey(b.from)));

  return { allSettingsByNixName, pathsBySource, hasOption, identifierRenames };
}

export function generateMigrationsData(
  deprecated: DeprecatedData,
  allPlugins: Readonly<Record<string, PluginConfig>>,
  pluginSources?: Readonly<Record<string, PluginConfig>>[]
): MigrationsJson {
  const pluginsByNixName = new Map(
    Object.entries(allPlugins).map(([name, config]) => [toNixIdentifier(name), config])
  );
  const { allSettingsByNixName, pathsBySource, hasOption, identifierRenames } = indexSources(
    pluginSources ?? [allPlugins]
  );

  // Merge settings when source names such as "platformIndicators" and
  // "PlatformIndicators" normalize to the same Nix identifier
  const settingRenamesByNixName = new Map<string, Record<string, string>>();
  for (const [pluginName, settings] of sortedEntries(deprecated.settingRenames ?? {})) {
    const nixName = toNixIdentifier(pluginName);
    if (!pluginsByNixName.has(nixName)) continue;
    Object.assign(
      settingRenamesByNixName.getOrInsertComputed(nixName, () => ({})),
      settings
    );
  }

  // Keep the last spelling of each normalized rename in sorted history order
  const renameEntries = new Map<string, { oldName: string; oldId: string; newId: string }>();
  for (const [oldName, entry] of sortedEntries(deprecated.renames)) {
    const newId = toNixIdentifier(entry.to);
    if (!pluginsByNixName.has(newId)) continue;
    const oldId = toNixIdentifier(oldName);
    if (oldId !== newId) renameEntries.set(`${oldId}->${newId}`, { oldName, oldId, newId });
  }

  const migrations: MigrationsJson = {
    renames: [],
    identifierRenames,
    removals: sortedEntries(deprecated.removals)
      .values()
      .filter(([name]) => !pluginsByNixName.has(toNixIdentifier(name)))
      .map(([name]) => toLegacyNixIdentifier(name))
      .toArray(),
  };
  const clientRenames: ClientMigrationRenameJson[] = [];

  for (const { oldName, oldId, newId } of renameEntries.values()) {
    // Every plugin has an enable option. Only alias an active name if the
    // old and new plugins belong to different clients
    const oldNameIsActive = pluginsByNixName.has(oldId);
    if (oldNameIsActive) {
      const oldKey = optionPathKey([oldId, 'enable']);
      const newKey = optionPathKey([newId, 'enable']);
      if (pathsBySource.some((paths) => paths.has(oldKey) && paths.has(newKey))) continue;
    }

    const targetPlugin = pluginsByNixName.get(newId);
    const legacyId = toLegacyNixIdentifier(oldName);
    if (!targetPlugin) {
      // Without a target schema, only the enable option can be forwarded
      if (!oldNameIsActive) {
        migrations.renames.push({ from: [legacyId, 'enable'], to: [newId, 'enable'], warn: false });
      }
      continue;
    }

    const uniquePairs = new Map<string, SettingNamePair>();
    for (const pair of settingNamePairs(targetPlugin)) {
      uniquePairs.set(optionPathKey([pair.legacy, pair.current]), pair);
    }
    const pairs = uniquePairs
      .values()
      .toArray()
      .sort((a, b) => a.current.localeCompare(b.current));
    for (const pair of pairs) {
      // Defaulted plugin options can warn even if the old name was never used
      const migration = mkRenameEntry(legacyId, newId, pair, false);
      if (oldNameIsActive) {
        clientRenames.push({ ...migration, declare: !hasOption(optionPathKey(migration.from)) });
      } else {
        migrations.renames.push(migration);
      }
    }
  }

  const settingRemovals = sortedEntries(deprecated.settingRemovals ?? {}).flatMap(
    ([pluginName, settings]) => {
      const nixName = toNixIdentifier(pluginName);
      if (!pluginsByNixName.has(nixName)) return [];
      const activeSettingNames = allSettingsByNixName.get(nixName);
      const renamedSettings = settingRenamesByNixName.get(nixName) ?? {};
      return sortedEntries(settings).flatMap(([settingName]) => {
        if (renamedSettings[settingName]) return [];
        const parts = settingName.split('.').map(toLegacyNixIdentifier);
        return activeSettingNames?.has(parts.join('.')) ? [] : [[nixName, ...parts]];
      });
    }
  );
  if (settingRemovals.length > 0) migrations.settingRemovals = settingRemovals;

  for (const [nixName, settings] of settingRenamesByNixName) {
    const activeSettingNames = allSettingsByNixName.get(nixName);
    const normalizedRenames = Object.entries(settings)
      .map(([oldSetting, newSetting]) => ({
        legacy: oldSetting.split('.').map(toLegacyNixIdentifier).join('.'),
        current: newSetting.split('.').map(toNixIdentifier).join('.'),
      }))
      .sort((a, b) => a.legacy.localeCompare(b.legacy));

    const legacyId = toLegacyNixIdentifier(nixName);
    const currentId = toNixIdentifier(nixName);
    for (const pair of normalizedRenames) {
      const migration = mkRenameEntry(legacyId, currentId, pair, true);
      if (!activeSettingNames?.has(pair.legacy)) {
        migrations.renames.push(migration);
        continue;
      }

      // An active option cannot also be declared as an alias in the same client
      const fromKey = optionPathKey(migration.from);
      const toKey = optionPathKey(migration.to);
      if (
        hasOption(toKey) &&
        !pathsBySource.some((paths) => paths.has(fromKey) && paths.has(toKey))
      ) {
        clientRenames.push({ ...migration, warn: false, declare: false });
      }
    }
  }

  if (clientRenames.length > 0) migrations.clientRenames = clientRenames;

  return migrations;
}

export function generateMigrationsJson(
  deprecated: DeprecatedData,
  allPlugins: Readonly<Record<string, PluginConfig>>,
  pluginSources?: Readonly<Record<string, PluginConfig>>[]
): string {
  return `${JSON.stringify(generateMigrationsData(deprecated, allPlugins, pluginSources), null, 2)}\n`;
}
