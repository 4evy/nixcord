import { toNixIdentifier } from '@nixcord/nix-generator/identifier';
import parseRules from '../../../modules/plugins/parse-rules.json';
import generatedMetadata from '../../../modules/plugins/schema/converter.json';
import phoenixMetadata from '../../../modules/plugins/schema/phoenix.json';
import moonlightCatalog from '../../../pkgs/moonlight/catalog.json';
import sunbirdCatalog from '../../../pkgs/sunbird/plugins/catalog.json';

type JsonObject = Record<string, unknown>;
type Assignment = [path: string, value: unknown];

type PluginSchema = {
  settings: Record<string, SettingSchema>;
};

type SettingSchema =
  | {
      default?: unknown;
      settings: Record<string, SettingSchema>;
    }
  | {
      default?: unknown;
      type: string;
    };

type PluginMetadata = Record<string, PluginSchema>;

class NixFloat extends Number {
  toString(): string {
    // Nix requires a decimal point even for integral floats and exponent notation
    return super.toString().replace(/^(-?\d+)(e|$)/, '$1.0$2');
  }
}

type ConverterStats = {
  configPluginCount: number;
  extraPluginCount: number;
  knownSettingCount: number;
  pluginCount: number;
  preservedSettingCount: number;
};

export type ConverterResult = {
  output: string;
  stats: ConverterStats;
  requiredSunbirdBundles?: string[];
};

type NormalizedPlugin = {
  inputName: string;
  nixName: string | null;
  schema: PluginSchema | null;
  value: JsonObject;
};

const pluginMetadata: PluginMetadata = generatedMetadata;

const internalPluginNames = new Set(
  [
    'AudioPlayerAPI',
    'BadgeAPI',
    'ChatInputButtonAPI',
    'CommandsAPI',
    'ConcatenatedComponentExtractor',
    'ConcatenatedModules',
    'ContextMenuAPI',
    'DynamicImageModalAPI',
    'ExtraContextMenusAPI',
    'HeaderBarAPI',
    'MemberListDecoratorsAPI',
    'MessageAccessoriesAPI',
    'MessageDecorationsAPI',
    'MessageEventsAPI',
    'MessagePopoverAPI',
    'MessageUpdaterAPI',
    'NicknameIconsAPI',
    'NoticesAPI',
    'NoTrack',
    'ProfileCollectionsAPI',
    'ProfileSectionsAPI',
    'ServerListAPI',
    'Settings',
    'SupportHelper',
    'UserAreaAPI',
    'UserSettingsAPI',
  ].map((name) => name.toLowerCase())
);

const pluginNameLookup = buildPluginNameLookup();

export function convertSettingsJsonToNix(input: string): ConverterResult {
  const parsed = parseSettingsJson(input);
  if (isObject(parsed)) {
    if (isObject(parsed.extensions) && !isObject(parsed.plugins)) {
      return convertMoonlightSettings(parsed.extensions, parsed);
    }
    if (isSunbirdSettings(parsed)) return convertSunbirdSettings(parsed);
    if (
      !isObject(parsed.plugins) &&
      !(isObject(parsed.settings) && isObject(parsed.settings.plugins)) &&
      Object.keys(parsed).some((key) => phoenixPluginKey.test(key))
    ) {
      return convertPhoenixEquicordSettings(parsed);
    }
  }

  const plugins = extractPlugins(parsed);
  const configPlugins: JsonObject = Object.create(null);
  const extraPlugins: JsonObject = Object.create(null);
  let knownSettingCount = 0;
  let preservedSettingCount = 0;

  for (const plugin of normalizePlugins(plugins)) {
    const configPlugin: JsonObject = Object.create(null);
    const extraPlugin: JsonObject = Object.create(null);
    const enabled = readEnabled(plugin.value);

    if (plugin.schema == null && isInternalPluginName(plugin.inputName)) continue;

    if (enabled === true) {
      if (plugin.schema != null) configPlugin.enable = true;
      else extraPlugin.enable = true;
    }

    if (plugin.schema == null || plugin.nixName == null) {
      copyPluginSettingsToExtra(plugin.value, extraPlugin);
      if (Object.keys(extraPlugin).some((key) => key !== 'enable')) {
        extraPlugins[plugin.inputName] = extraPlugin;
        preservedSettingCount += Object.keys(extraPlugin).filter((key) => key !== 'enable').length;
      }
      continue;
    }

    for (const [inputSettingName, settingValue] of Object.entries(plugin.value)) {
      if (inputSettingName === 'enabled' || inputSettingName === 'enable') continue;

      const mapped = mapSettingName(plugin.nixName, inputSettingName, plugin.schema.settings);
      if (mapped == null) {
        extraPlugin[inputSettingName] = settingValue;
        preservedSettingCount += 1;
        continue;
      }

      const target = mapped.schema;
      const normalizedValue = normalizeSettingValue(settingValue, target);
      if (shouldOmitKnownSettingValue(target, normalizedValue)) continue;

      configPlugin[mapped.nixName] =
        isObject(normalizedValue) && isNestedSetting(target)
          ? convertNestedSettings(mapped.nixName, normalizedValue, target.settings)
          : normalizedValue;
      knownSettingCount += 1;
    }

    if (Object.keys(configPlugin).length > 0) {
      configPlugins[plugin.nixName] = configPlugin;
    }

    if (Object.keys(extraPlugin).length > 0) {
      extraPlugins[plugin.nixName] = extraPlugin;
    }
  }

  const assignments: Assignment[] = [];
  if (Object.keys(configPlugins).length > 0) assignments.push(['config.plugins', configPlugins]);
  if (Object.keys(extraPlugins).length > 0) assignments.push(['extraConfig.plugins', extraPlugins]);
  if (isObject(parsed) && typeof parsed.quickCss === 'string' && parsed.quickCss.length > 0) {
    assignments.push(['quickCss', parsed.quickCss], ['config.useQuickCss', true]);
  }

  if (!assignments.length) {
    throw new Error('No non-default plugin settings were found in this JSON.');
  }

  return {
    output: printNixcordAttrs(assignments),
    stats: {
      configPluginCount: Object.keys(configPlugins).length,
      extraPluginCount: Object.keys(extraPlugins).length,
      knownSettingCount,
      pluginCount: Object.keys(plugins).length,
      preservedSettingCount,
    },
  };
}

const phoenixPluginKey = /^plugins\.([^.]+)\..+/;

const phoenixOptions = new Map<string, { plugin: string; setting: string }>();
for (const [plugin, metadata] of Object.entries(phoenixMetadata)) {
  const prefix = `plugins.${metadata.upstreamName}.`;
  if (!('required' in metadata)) {
    phoenixOptions.set(`${prefix}enabled`, { plugin, setting: 'enable' });
  }
  for (const [setting, name] of Object.entries(metadata.settings)) {
    phoenixOptions.set(prefix + name, { plugin, setting });
  }
}

function convertPhoenixEquicordSettings(input: JsonObject): ConverterResult {
  const plugins: Record<string, JsonObject> = Object.create(null);
  const settings: JsonObject = Object.create(null);
  const pluginNames = new Set<string>();
  const extraPlugins = new Set<string>();
  let knownSettingCount = 0;
  let preservedSettingCount = 0;

  for (const [key, value] of Object.entries(input)) {
    const name = phoenixPluginKey.exec(key)?.[1];
    if (name) pluginNames.add(name);

    const option = phoenixOptions.get(key);
    if (!option) {
      settings[key] = value;
      if (name) extraPlugins.add(name);
      preservedSettingCount += 1;
      continue;
    }

    const { plugin, setting } = option;
    if (setting === 'enable' && typeof value !== 'boolean') {
      throw new Error(`Expected a boolean for "${key}".`);
    }
    plugins[plugin] ??= Object.create(null);
    plugins[plugin][setting] = value;
    if (setting !== 'enable') knownSettingCount += 1;
  }

  const assignments: Assignment[] = [];
  const configPluginCount = Object.keys(plugins).length;
  if (configPluginCount) assignments.push(['config.plugins.equicordPhoenix', plugins]);
  if (preservedSettingCount) assignments.push(['discord.phoenix.equicord.settings', settings]);
  return {
    output: printNixcordAttrs(assignments),
    stats: {
      configPluginCount,
      extraPluginCount: extraPlugins.size,
      knownSettingCount,
      pluginCount: pluginNames.size,
      preservedSettingCount,
    },
  };
}

function convertMoonlightSettings(extensions: JsonObject, input: JsonObject): ConverterResult {
  const plugins: JsonObject = Object.create(null);
  const extra: JsonObject = Object.create(null);
  const settings = { ...input };
  delete settings.extensions;
  let knownSettingCount = 0;
  let preservedSettingCount = Object.keys(settings).length;

  for (const [id, entry] of Object.entries(extensions)) {
    const value = typeof entry === 'boolean' ? { enabled: entry } : entry;
    if (!isObject(value) || ('enabled' in value && typeof value.enabled !== 'boolean')) {
      throw new Error(`Expected a switch or extension settings for Moonlight "${id}".`);
    }
    const { enabled, config = {}, ...other } = value;
    if (!isObject(config)) throw new Error(`Expected an object for "${id}.config".`);
    if (!Object.hasOwn(moonlightCatalog.plugins, id)) {
      extra[id] = entry;
      preservedSettingCount += Object.keys(config).length;
      continue;
    }

    const schema = moonlightCatalog.plugins[id as keyof typeof moonlightCatalog.plugins];
    const plugin: JsonObject = Object.create(null);
    const unknown: JsonObject = Object.create(null);
    if (enabled !== undefined) plugin.enable = enabled;
    for (const [key, pref] of Object.entries(config)) {
      if (Object.hasOwn(schema.settings, key)) {
        plugin[key] = pref;
        knownSettingCount++;
      } else {
        unknown[key] = pref;
        preservedSettingCount++;
      }
    }
    if (Object.keys(plugin).length) plugins[id] = plugin;
    if (Object.keys(unknown).length) other.config = unknown;
    if (Object.keys(other).length) extra[id] = other;
  }

  const assignments: Assignment[] = [];
  const configPluginCount = Object.keys(plugins).length;
  const extraPluginCount = Object.keys(extra).length;
  if (configPluginCount) assignments.push(['config.plugins.moonlight', plugins]);
  if (extraPluginCount) settings.extensions = extra;
  if (Object.keys(settings).length) assignments.push(['moonlight.settings', settings]);
  if (!assignments.length) throw new Error('No Moonlight settings were found in this JSON.');
  return {
    output: printNixcordAttrs(assignments),
    stats: {
      configPluginCount,
      extraPluginCount,
      knownSettingCount,
      pluginCount: Object.keys(extensions).length,
      preservedSettingCount,
    },
  };
}

function isSunbirdSettings(input: JsonObject): boolean {
  if (Array.isArray(input.enabled) || Array.isArray(input.disabled)) return true;
  if (isObject(input.plugins)) return false;

  // Sunbird defaults missing lists to empty, while backups wrap settings.plugins
  const { settings } = input;
  if (isObject(settings) && 'plugins' in settings) return false;
  return (
    ('enabled' in input && !isObject(input.enabled)) ||
    ('disabled' in input && !isObject(input.disabled)) ||
    (isObject(settings) && Object.values(settings).some(isObject))
  );
}

function sunbirdIds(value: unknown, key: 'enabled' | 'disabled'): Set<string> {
  if (value === undefined) return new Set();
  if (!Array.isArray(value) || !value.every((id) => typeof id === 'string')) {
    throw new Error(`Expected Sunbird "${key}" to be a list of plugin IDs.`);
  }
  return new Set(value);
}

function isSunbirdSetting(value: unknown): boolean {
  return (
    typeof value === 'boolean' ||
    typeof value === 'string' ||
    (typeof value === 'number' && Number.isFinite(value)) ||
    (Array.isArray(value) && value.every((item) => typeof item === 'string'))
  );
}

function convertSunbirdSettings(input: JsonObject): ConverterResult {
  const enabled = sunbirdIds(input.enabled, 'enabled');
  const disabled = sunbirdIds(input.disabled, 'disabled');
  const settings = input.settings === undefined ? {} : input.settings;
  if (!isObject(settings)) throw new Error('Expected Sunbird "settings" to be a plugin map.');

  const plugins: JsonObject = Object.create(null);
  const ids = new Set([...enabled, ...disabled, ...Object.keys(settings)]);
  let knownSettingCount = 0;
  for (const id of [...ids].sort()) {
    if (!/^[A-Za-z0-9_-]+$/.test(id)) {
      throw new Error(
        `Invalid Sunbird plugin ID ${JSON.stringify(id)}. Use letters, digits, hyphens or underscores.`
      );
    }
    if (enabled.has(id) && disabled.has(id)) {
      throw new Error(`Sunbird plugin "${id}" is both enabled and disabled. Keep it in one list.`);
    }

    const plugin: JsonObject = Object.create(null);
    if (enabled.has(id) || disabled.has(id)) plugin.enable = enabled.has(id);

    const prefs = Object.hasOwn(settings, id) ? settings[id] : {};
    if (!isObject(prefs))
      throw new Error(`Expected an object of settings for Sunbird plugin "${id}".`);
    for (const [key, value] of Object.entries(prefs)) {
      if (key === 'enable') {
        throw new Error(
          `Cannot convert "${id}.enable". Nixcord reserves "enable" for the plugin switch.`
        );
      }
      if (!isSunbirdSetting(value)) {
        throw new Error(
          `Expected a boolean, number, string or list of strings for "${id}.${key}".`
        );
      }
      plugin[key] =
        typeof value === 'number' && !Number.isSafeInteger(value) ? new NixFloat(value) : value;
      knownSettingCount += 1;
    }
    if (Object.keys(plugin).length) plugins[id] = plugin;
  }

  const pluginCount = Object.keys(plugins).length;
  if (!pluginCount) throw new Error('No Sunbird plugin choices were found in this JSON.');
  return {
    output: printNixcordAttrs([['config.plugins.sunbird', plugins]]),
    requiredSunbirdBundles: [...enabled].filter((id) => !Object.hasOwn(sunbirdCatalog.plugins, id)),
    stats: {
      configPluginCount: pluginCount,
      extraPluginCount: 0,
      knownSettingCount,
      pluginCount: ids.size,
      preservedSettingCount: 0,
    },
  };
}

function parseSettingsJson(input: string): unknown {
  try {
    return JSON.parse(input);
  } catch (error) {
    const message = error instanceof Error ? error.message : String(error);
    throw new Error(`Invalid JSON: ${message}`);
  }
}

function extractPlugins(parsed: unknown): JsonObject {
  if (!isObject(parsed)) throw new Error('Expected a JSON object.');

  const settings = parsed.settings;
  if (isObject(settings) && isObject(settings.plugins)) return settings.plugins;
  if (isObject(parsed.plugins)) return parsed.plugins;

  const looksLikePluginMap = Object.values(parsed).some(
    (value) => isObject(value) && ('enabled' in value || 'enable' in value)
  );
  if (looksLikePluginMap) return parsed;

  throw new Error(
    'Expected Vencord/Equicord settings with a plugins object. For Moonlight, paste the branch JSON with an extensions object. For Equicord on Phoenix, paste settings.json with flat plugins.<name>.<setting> keys. For Sunbird, paste plugins.json.'
  );
}

function normalizePlugins(plugins: JsonObject): NormalizedPlugin[] {
  return Object.entries(plugins)
    .filter((entry): entry is [string, JsonObject] => isObject(entry[1]))
    .map(([inputName, value]) => {
      const nixName = pluginNameLookup.get(inputName.toLowerCase()) ?? null;
      const schema = nixName == null ? null : (pluginMetadata[nixName] ?? null);

      return { inputName, nixName, schema, value };
    })
    .sort((left, right) =>
      (left.nixName ?? toNixIdentifier(left.inputName)).localeCompare(
        right.nixName ?? toNixIdentifier(right.inputName)
      )
    );
}

function buildPluginNameLookup(): Map<string, string> {
  const lookup = new Map<string, string>();
  const pluginRenames = parseRules.pluginRenames as Record<string, string>;

  for (const nixName of Object.keys(pluginMetadata)) {
    lookup.set(nixName.toLowerCase(), nixName);
    lookup.set(toNixIdentifier(nixName).toLowerCase(), nixName);

    const upstreamName = pluginRenames[nixName];
    if (upstreamName) lookup.set(upstreamName.toLowerCase(), nixName);
  }

  return lookup;
}

function readEnabled(value: JsonObject): boolean | undefined {
  if (typeof value.enabled === 'boolean') return value.enabled;
  if (typeof value.enable === 'boolean') return value.enable;
  return undefined;
}

function isInternalPluginName(name: string): boolean {
  return internalPluginNames.has(name.toLowerCase());
}

function copyPluginSettingsToExtra(source: JsonObject, target: JsonObject): void {
  for (const [key, value] of Object.entries(source)) {
    if (key === 'enabled' || key === 'enable') continue;
    target[key] = value;
  }
}

function convertNestedSettings(
  pluginName: string,
  values: JsonObject,
  schema: Record<string, SettingSchema>
): JsonObject {
  const converted: JsonObject = Object.create(null);

  for (const [name, value] of Object.entries(values)) {
    const mapped = mapSettingName(pluginName, name, schema);
    if (mapped == null) {
      converted[name] = value;
      continue;
    }

    const normalizedValue = normalizeSettingValue(value, mapped.schema);
    if (shouldOmitKnownSettingValue(mapped.schema, normalizedValue)) continue;

    converted[mapped.nixName] =
      isObject(normalizedValue) && isNestedSetting(mapped.schema)
        ? convertNestedSettings(mapped.nixName, normalizedValue, mapped.schema.settings)
        : normalizedValue;
  }

  return converted;
}

function mapSettingName(
  pluginName: string,
  inputName: string,
  schema: Record<string, SettingSchema>
): { nixName: string; schema: SettingSchema } | null {
  if (Object.hasOwn(schema, inputName)) return { nixName: inputName, schema: schema[inputName] };

  // Generated option declarations add enable to nested groups outside the JSON schema
  if (inputName === 'enabled' || inputName === 'enable') {
    return { nixName: 'enable', schema: { type: 'types.bool' } };
  }

  const settingRenames = (parseRules.settingRenames as Record<string, Record<string, string>>)[
    pluginName
  ];
  const renamed = settingRenames
    ? Object.entries(settingRenames).find(
        ([, upstreamName]) => stripQuotes(upstreamName) === inputName
      )
    : undefined;

  if (renamed && Object.hasOwn(schema, renamed[0]))
    return { nixName: renamed[0], schema: schema[renamed[0]] };

  const normalized = toNixIdentifier(inputName);
  if (Object.hasOwn(schema, normalized)) return { nixName: normalized, schema: schema[normalized] };

  return null;
}

function stripQuotes(value: string): string {
  if (value.length >= 2 && value.startsWith('"') && value.endsWith('"')) return value.slice(1, -1);
  return value;
}

function isNestedSetting(
  setting: SettingSchema
): setting is { settings: Record<string, SettingSchema> } {
  return 'settings' in setting && isObject(setting.settings);
}

function shouldOmitKnownSettingValue(schema: SettingSchema, value: unknown): boolean {
  if (!('default' in schema)) return false;
  return isJsonEqual(
    value instanceof NixFloat ? value.valueOf() : value,
    normalizeDefaultValue(schema.default)
  );
}

function normalizeSettingValue(value: unknown, schema: SettingSchema): unknown {
  if (isNestedSetting(schema) || schema.type !== 'types.float') return value;

  const numericValue = typeof value === 'string' && value.trim() !== '' ? Number(value) : value;

  return typeof numericValue === 'number' && Number.isFinite(numericValue)
    ? new NixFloat(numericValue)
    : value;
}

function normalizeDefaultValue(value: unknown): unknown {
  if (isObject(value) && Object.keys(value).length === 1 && typeof value.__nixRaw === 'string') {
    try {
      return JSON.parse(value.__nixRaw);
    } catch {
      return value.__nixRaw;
    }
  }

  return value;
}

function isJsonEqual(left: unknown, right: unknown): boolean {
  if (Object.is(left, right)) return true;

  if (Array.isArray(left) || Array.isArray(right)) {
    if (!Array.isArray(left) || !Array.isArray(right)) return false;
    if (left.length !== right.length) return false;
    return left.every((item, index) => isJsonEqual(item, right[index]));
  }

  if (isObject(left) || isObject(right)) {
    if (!isObject(left) || !isObject(right)) return false;

    const leftKeys = Object.keys(left).sort();
    const rightKeys = Object.keys(right).sort();
    if (!isJsonEqual(leftKeys, rightKeys)) return false;

    return leftKeys.every((key) => isJsonEqual(left[key], right[key]));
  }

  return false;
}

function isObject(value: unknown): value is JsonObject {
  return value != null && typeof value === 'object' && !Array.isArray(value);
}

function printNixcordAttrs(assignments: Assignment[]): string {
  const lines = assignments.map(([path, value]) => {
    return `  programs.nixcord.${path} = ${printNixValue(value, 1)};`;
  });

  return `{\n${lines.join('\n')}\n}\n`;
}

function printNixValue(value: unknown, level: number): string {
  if (value == null) return 'null';
  if (value instanceof NixFloat) return value.toString();
  if (typeof value === 'boolean') return value ? 'true' : 'false';
  if (typeof value === 'number') return Number.isFinite(value) ? String(value) : 'null';
  if (typeof value === 'string') return quoteNixString(value);
  if (Array.isArray(value)) return printNixList(value, level);
  if (isObject(value)) return printNixObject(value, level);
  return quoteNixString(String(value));
}

function printNixObject(value: JsonObject, level: number): string {
  const entries = Object.entries(value).filter(([, entryValue]) => entryValue !== undefined);
  if (entries.length === 0) return '{ }';

  const indent = '  '.repeat(level);
  const childIndent = '  '.repeat(level + 1);
  const lines = entries.map(([key, entryValue]) => {
    if (isEnableOnlyObject(entryValue)) {
      return `${childIndent}${quoteAttrName(key)}.enable = ${printNixValue(entryValue.enable, level + 1)};`;
    }

    return `${childIndent}${quoteAttrName(key)} = ${printNixValue(entryValue, level + 1)};`;
  });

  return `{\n${lines.join('\n')}\n${indent}}`;
}

function printNixList(value: unknown[], level: number): string {
  if (value.length === 0) return '[ ]';
  if (value.every((item) => !isObject(item) && !Array.isArray(item))) {
    return `[ ${value.map((item) => printNixValue(item, level)).join(' ')} ]`;
  }

  const indent = '  '.repeat(level);
  const childIndent = '  '.repeat(level + 1);
  return `[\n${value.map((item) => `${childIndent}${printNixValue(item, level + 1)}`).join('\n')}\n${indent}]`;
}

export function quoteAttrName(name: string): string {
  if (/^(assert|else|if|in|inherit|let|or|rec|then|with)$/.test(name)) return quoteNixString(name);
  return /^[A-Za-z_][A-Za-z0-9_'-]*$/.test(name) ? name : quoteNixString(name);
}

function isEnableOnlyObject(value: unknown): value is { enable: unknown } {
  return isObject(value) && Object.keys(value).length === 1 && 'enable' in value;
}

function quoteNixString(value: string): string {
  return `"${value
    .replace(/\\/g, '\\\\')
    .replace(/"/g, '\\"')
    .replace(/\$\{/g, '\\${')
    .replace(/\n/g, '\\n')
    .replace(/\r/g, '\\r')
    .replace(/\t/g, '\\t')}"`;
}
