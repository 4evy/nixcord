import type {
  DeprecatedData,
  DeprecatedRenameEntry,
  Logger,
  PluginConfig,
  PluginMigrationInfo,
  SettingRename,
} from '@nixcord/domain';
import { REMOVAL_EXPIRY_DAYS, RENAME_EXPIRY_DAYS, sortedEntries } from '@nixcord/domain';
import fse from 'fs-extra';
import { join } from 'pathe';
import * as v from 'valibot';

/** Plugin names must be valid Nix identifiers (no dots or other special chars) */
function isValidPluginName(name: string): boolean {
  return v.is(PluginNameSchema, name);
}

function isExpired(dateStr: string, expiryDays: number): boolean {
  return Date.now() - Date.parse(dateStr) > expiryDays * 86_400_000;
}

// Persisted history is best-effort: keep valid entries even if another entry is malformed
const historyRecord = <T>(
  key: v.GenericSchema<unknown, string>,
  value: v.GenericSchema<unknown, T>
) => {
  const entrySchema = v.tuple([key, value]);
  return v.fallback(
    v.pipe(
      v.record(v.string(), v.unknown()),
      v.transform((record) =>
        Object.fromEntries(
          Object.entries(record).flatMap((entry) => {
            const result = v.safeParse(entrySchema, entry);
            return result.success ? [result.output] : [];
          })
        )
      )
    ),
    () => ({})
  );
};

const PluginNameSchema = v.pipe(v.string(), v.regex(/^[a-zA-Z_][a-zA-Z0-9_]*$/));
const RemovalEntrySchema = v.object({ date: v.pipe(v.string(), v.minLength(1)) });
const DeprecatedHistorySchema = v.fallback(
  v.object({
    renames: historyRecord(
      PluginNameSchema,
      v.object({
        to: PluginNameSchema,
        date: v.fallback(v.optional(v.pipe(v.string(), v.minLength(1))), undefined),
      })
    ),
    removals: historyRecord(PluginNameSchema, RemovalEntrySchema),
    settingRenames: historyRecord(v.string(), v.record(v.string(), v.string())),
    settingRemovals: historyRecord(PluginNameSchema, historyRecord(v.string(), RemovalEntrySchema)),
  }),
  () => ({ renames: {}, removals: {}, settingRenames: {}, settingRemovals: {} })
);

async function readDeprecatedJson(filePath: string): Promise<DeprecatedData> {
  const parsed: unknown = await fse.readJson(filePath).catch(() => undefined);
  return v.parse(DeprecatedHistorySchema, parsed);
}

export function generateDeprecatedJson(data: DeprecatedData): string {
  const output: Required<DeprecatedData> = {
    renames: {},
    removals: {},
    settingRenames: {},
    settingRemovals: {},
  };

  // Renames: permanent first, then dated (sorted)
  const { permanent = [], dated = [] } = Object.groupBy(sortedEntries(data.renames), ([, entry]) =>
    entry.date ? 'dated' : 'permanent'
  );
  for (const [name, { to }] of permanent) output.renames[name] = { to };
  for (const [name, { to, date }] of dated) output.renames[name] = { to, date };

  for (const [name, entry] of sortedEntries(data.removals)) {
    output.removals[name] = { date: entry.date };
  }

  for (const [pluginName, settings] of sortedEntries(data.settingRenames)) {
    output.settingRenames[pluginName] = Object.fromEntries(sortedEntries(settings));
  }

  for (const [pluginName, settings] of sortedEntries(data.settingRemovals ?? {})) {
    output.settingRemovals[pluginName] = Object.fromEntries(sortedEntries(settings));
  }

  return `${JSON.stringify(output, null, 2)}\n`;
}

/**
 * Remove A -> B / B -> A pairs left by reversals in Git history
 */
function removeCircularRenames(renames: Record<string, DeprecatedRenameEntry>): void {
  for (const [from, { to }] of Object.entries(renames)) {
    if (renames[to]?.to === from) {
      delete renames[from];
      delete renames[to];
    }
  }
}

function removeSelfRenames(
  renames: Record<string, DeprecatedRenameEntry>,
  normalize: (name: string) => string
): void {
  for (const [from, entry] of Object.entries(renames)) {
    if (normalize(from) === normalize(entry.to)) {
      delete renames[from];
    }
  }
}

function collectSettingNames(
  config: Readonly<PluginConfig>,
  prefix = '',
  names = new Set<string>()
): Set<string> {
  for (const [key, setting] of Object.entries(config.settings)) {
    const name = prefix ? `${prefix}.${key}` : key;
    names.add(name);
    if ('settings' in setting) collectSettingNames(setting, name, names);
  }
  return names;
}

export async function updateDeprecatedPlugins(
  migrations: PluginMigrationInfo | undefined,
  pluginsDir: string,
  verbose: boolean,
  logger: Logger,
  settingRenames: SettingRename[] = [],
  activePluginNames?: Set<string>,
  normalizePluginName?: (name: string) => string,
  activePlugins?: Readonly<Record<string, PluginConfig>>
): Promise<DeprecatedData> {
  const deprecatedPath = join(pluginsDir, 'deprecated.json');
  const existing = await readDeprecatedJson(deprecatedPath);
  const normalize = normalizePluginName ?? ((n: string) => n);

  if (migrations) {
    pruneExpiredHistory(existing);
    mergeObservedPluginHistory(existing, migrations, normalize);
  }
  reconcilePluginHistory(existing, normalize, activePluginNames, normalizePluginName !== undefined);
  mergeObservedSettingRenames(existing, settingRenames, normalize);
  reconcileSettingHistory(existing, normalize, activePlugins);

  const json = generateDeprecatedJson(existing);
  await fse.writeFile(deprecatedPath, json);

  if (verbose) {
    const renameCount = Object.keys(existing.renames).length;
    const deletionCount = Object.keys(existing.removals).length;
    logger.info(`Updated deprecated.json: ${renameCount} renames, ${deletionCount} removals`);
  }

  return existing;
}

function pruneExpiredHistory(existing: DeprecatedData): void {
  // Prune expired history first so migrations still declared upstream can
  // replace their expired entries with the current observation date
  for (const [name, entry] of Object.entries(existing.renames)) {
    if (!entry.date || isExpired(entry.date, RENAME_EXPIRY_DAYS)) {
      delete existing.renames[name];
    }
  }
  for (const [name, entry] of Object.entries(existing.removals)) {
    if (isExpired(entry.date, REMOVAL_EXPIRY_DAYS)) {
      delete existing.removals[name];
    }
  }
  for (const [pluginName, settings] of Object.entries(existing.settingRemovals ?? {})) {
    for (const [settingName, entry] of Object.entries(settings)) {
      if (isExpired(entry.date, REMOVAL_EXPIRY_DAYS)) delete settings[settingName];
    }
    if (Object.keys(settings).length === 0) delete existing.settingRemovals![pluginName];
  }
}

function mergeObservedPluginHistory(
  existing: DeprecatedData,
  migrations: PluginMigrationInfo,
  normalize: (name: string) => string
): void {
  // Merge new renames (skip dot-named plugins, don't overwrite existing entries)
  for (const rename of migrations.renames) {
    if (!isValidPluginName(rename.oldName) || !isValidPluginName(rename.newName)) continue;
    const [date] = rename.commitDate.split('T', 1);
    if (isExpired(date, RENAME_EXPIRY_DAYS)) continue;
    existing.renames[rename.oldName] ??= { to: rename.newName, date };
  }

  // Merge new deletions (skip dot-named plugins)
  for (const deletion of migrations.deletions) {
    if (!isValidPluginName(deletion.pluginName)) continue;
    const [date] = deletion.commitDate.split('T', 1);
    if (isExpired(date, REMOVAL_EXPIRY_DAYS)) continue;
    existing.removals[deletion.pluginName] ??= { date };
  }

  // Merge settings removed from active plugins
  for (const removal of migrations.settingRemovals ?? []) {
    if (!isValidPluginName(removal.plugin) || !isValidPluginName(removal.setting)) continue;
    const [date] = removal.commitDate.split('T', 1);
    if (isExpired(date, REMOVAL_EXPIRY_DAYS)) continue;
    const pluginName = normalize(removal.plugin);
    const removals = (existing.settingRemovals ??= {});
    const settings = (removals[pluginName] ??= {});
    settings[removal.setting] ??= { date };
  }
}

function reconcilePluginHistory(
  existing: DeprecatedData,
  normalize: (name: string) => string,
  activePluginNames: Set<string> | undefined,
  normalizeNames: boolean
): void {
  removeCircularRenames(existing.renames);

  let activeNames: Set<string> | Map<string, string> | undefined = activePluginNames;
  if (activePluginNames && normalizeNames) {
    const activeNameByNormalizedName = new Map<string, string>();
    const activeNameByLowercaseName = new Map<string, string>();
    for (const name of activePluginNames) {
      activeNameByNormalizedName.set(normalize(name), name);
      activeNameByLowercaseName.set(name.toLowerCase(), name);
    }
    activeNames = activeNameByNormalizedName;
    for (const entry of Object.values(existing.renames)) {
      entry.to =
        activeNameByNormalizedName.get(normalize(entry.to)) ??
        activeNameByLowercaseName.get(entry.to.toLowerCase()) ??
        entry.to;
    }
  }
  removeSelfRenames(existing.renames, normalize);

  // A rename must not also remove the plugin. Compare names without case
  // because Git history may contain different spellings
  const renameKeysLower = new Set(Object.keys(existing.renames).map((key) => key.toLowerCase()));
  for (const name of Object.keys(existing.removals)) {
    // An active plugin may appear deleted in Git after a file move
    if (
      existing.renames[name] ||
      renameKeysLower.has(name.toLowerCase()) ||
      activeNames?.has(normalize(name))
    ) {
      delete existing.removals[name];
    }
  }
}

function mergeObservedSettingRenames(
  existing: DeprecatedData,
  settingRenames: SettingRename[],
  normalize: (name: string) => string
): void {
  // Merge setting renames from migratePluginSetting() calls
  for (const rename of settingRenames) {
    const nixName = normalize(rename.pluginName);
    const renames = (existing.settingRenames[nixName] ??= {});
    if (renames[rename.newSetting] === rename.oldSetting) delete renames[rename.newSetting];
    renames[rename.oldSetting] = rename.newSetting;
    const removals = existing.settingRemovals?.[nixName];
    if (removals) {
      delete removals[rename.oldSetting];
      if (Object.keys(removals).length === 0) delete existing.settingRemovals?.[nixName];
    }
  }
}

function reconcileSettingHistory(
  existing: DeprecatedData,
  normalize: (name: string) => string,
  activePlugins: Readonly<Record<string, PluginConfig>> | undefined
): void {
  // Deduplicate settingRenames by normalized name (e.g. "PlatformIndicators" ->
  // "platformIndicators")
  {
    const deduped: Record<string, Record<string, string>> = {};
    for (const [key, settings] of Object.entries(existing.settingRenames)) {
      Object.assign((deduped[normalize(key)] ??= {}), settings);
    }
    existing.settingRenames = deduped;
  }

  // Use the current schema to resolve circular pairs left by older generators
  // that read an upstream migration in the wrong direction
  if (activePlugins) {
    const activeSettingsByPlugin = new Map(
      Object.entries(activePlugins).map(([name, config]) => [
        normalize(name),
        collectSettingNames(config),
      ])
    );
    for (const [pluginName, renames] of Object.entries(existing.settingRenames)) {
      const activeSettings = activeSettingsByPlugin.get(normalize(pluginName));
      if (!activeSettings) continue;
      for (const [from, to] of Object.entries(renames)) {
        if (renames[to] !== from) continue;
        if (activeSettings.has(to) && !activeSettings.has(from)) delete renames[to];
        else if (activeSettings.has(from) && !activeSettings.has(to)) delete renames[from];
      }
    }
  }
}
