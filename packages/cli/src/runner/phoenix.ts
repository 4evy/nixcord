import { toNixIdentifier } from '@nixcord/nix-generator';
import fse from 'fs-extra';
import { resolve } from 'pathe';
import { nixValue } from './schema.js';

// Equicord-2's bundle metadata, not the Electron definePlugin API
interface Setting {
  type:
    | 'string'
    | 'boolean'
    | 'number'
    | 'bigint'
    | 'slider'
    | 'select'
    | 'custom'
    | 'component'
    | 'list'
    | 'object';
  description?: string;
  displayName?: string;
  default?: unknown;
  options?: { value: string | number | boolean; default?: boolean }[];
}

interface Plugin {
  name: string;
  description: string;
  required?: boolean;
  enabledByDefault?: boolean;
  settings?: Record<string, Setting>;
}

// The loader registers these in Rust, outside the JS bundler
const nativePlugins: Plugin[] = [
  { name: 'BadgeAPI', description: 'Register plugin badges.', required: true },
  { name: 'NoBuildExpiry', description: 'Keep using Discord after build expiry.', required: true },
  {
    name: 'DevTools',
    description: 'Unlock Phoenix developer tools on macOS.',
    enabledByDefault: true,
  },
  {
    name: 'NoTrack',
    description: 'Block analytics and crash reporting.',
    required: true,
    settings: {
      disableAnalytics: { type: 'boolean', description: 'Block Discord analytics.', default: true },
      allowBadgeTracking: {
        type: 'boolean',
        description: 'Allow events needed for badges.',
        default: true,
      },
    },
  },
  {
    name: 'Settings',
    description: 'Add Equicord settings and debug information.',
    required: true,
    settings: {
      settingsLocation: {
        type: 'select',
        description: 'Position of the Equicord section in Discord settings.',
        options: [
          'top',
          'belowGeneral',
          'belowBilling',
          'belowExperience',
          'belowGames',
          'bottom',
        ].map((value) => ({ value })),
      },
    },
  },
];

function option(type: string, description: string, value?: unknown): string {
  const fallback = value === undefined ? '' : `default = ${nixValue(value)};`;
  return `lib.options.mkOption { type = lib.types.${type}; description = ${nixValue(description)}; ${fallback} }`;
}

function settingOption(name: string, setting: Setting): string {
  const description = setting.description || setting.displayName || name;
  const value = setting.default;
  switch (setting.type) {
    case 'string':
      return option('str', description, value ?? '');
    case 'bigint':
      return option('strMatching "-?[0-9]+"', description, value ?? '0');
    case 'boolean':
      return option('bool', description, value ?? false);
    case 'number':
    case 'slider':
      return option('number', description, value ?? 0);
    case 'select': {
      const choices = setting.options;
      if (!choices?.length) throw new Error(`Missing choices for ${name}`);
      const values = [...new Set(choices.map((choice) => choice.value))];
      return option(
        `enum ${nixValue(values)}`,
        description,
        value ?? choices.find((choice) => choice.default)?.value ?? values[0]
      );
    }
    case 'list':
      return option('listOf lib.types.json', description);
    case 'object':
      return option('attrsOf lib.types.json', description);
    case 'custom':
      return option(typeof value === 'string' ? 'str' : 'json', description, value);
    default:
      throw new Error(`Unsupported Phoenix setting ${name}: ${setting.type}`);
  }
}

export async function writePhoenixOptions(catalog: string, pluginsDir: string): Promise<number> {
  const bundled: Plugin[] = await fse.readJson(catalog);
  if (!bundled.length) throw new Error('Empty Equicord Phoenix catalog');
  const schema: Record<
    string,
    { upstreamName: string; settings: Record<string, string>; required?: boolean }
  > = Object.create(null);
  const options = ['# Generated from the Equicord Phoenix plugin bundle', '{ lib }: {'];
  for (const plugin of [...nativePlugins, ...bundled]) {
    const name = toNixIdentifier(plugin.name);
    if (schema[name]) throw new Error(`Duplicate Phoenix plugin: ${name}`);
    const settings: Record<string, string> = Object.create(null);
    schema[name] = {
      upstreamName: plugin.name,
      settings,
      ...(plugin.required && { required: true }),
    };
    const enable = plugin.required
      ? option('enum [ true ]', `Always enabled. ${plugin.description}`, true)
      : option('bool', plugin.description, plugin.enabledByDefault ?? false);
    options.push(`${nixValue(name)} = { enable = ${enable};`);
    for (const [key, setting] of Object.entries(plugin.settings ?? {})) {
      if (setting.type === 'component') continue;
      const id = toNixIdentifier(key);
      if (id === 'enable' || settings[id])
        throw new Error(`Duplicate Phoenix setting: ${name}.${id}`);
      settings[id] = key;
      options.push(`${nixValue(id)} = ${settingOption(key, setting)};`);
    }
    options.push('};');
  }
  options.push('}', '');
  await fse.outputFile(resolve(pluginsDir, 'options/phoenix.nix'), options.join('\n'));
  await fse.outputJson(resolve(pluginsDir, 'schema/phoenix.json'), schema, { spaces: 2 });
  return Object.keys(schema).length;
}
