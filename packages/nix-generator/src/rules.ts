import type { PluginConfig } from '@nixcord/domain';
import { sortedEntries } from '@nixcord/domain';
import { toNixIdentifier } from './identifier.js';

const baseUpperNames = [
  'usrbg',
  'webhook',
  'owner',
  'administrator',
  'moderatorStaff',
  'moderator',
  'voiceModerator',
  'chatModerator',
  'skipHostUpdate',
  'dangerousEnableDevtoolsOnlyEnableIfYouKnowWhatYoureDoing',
  'minWidth',
  'minHeight',
  'isMaximized',
  'isMinimized',
  'windowBounds',
  'openOnStartup',
  'minimizeToTray',
] as const;

export function generateParseRulesModule(
  shared: Readonly<Record<string, PluginConfig>>,
  vencordOnly: Readonly<Record<string, PluginConfig>>,
  equicordOnly: Readonly<Record<string, PluginConfig>>
): string {
  const lowerPluginTitles = new Set<string>();
  const pluginRenames: Record<string, string> = {};
  const settingRenames: Record<string, Record<string, string>> = {};

  function collectSettingRenames(parent: string, config: Readonly<PluginConfig>): void {
    for (const setting of Object.values(config.settings)) {
      const nixName = toNixIdentifier(setting.name);
      if (nixName !== setting.name) {
        (settingRenames[parent] ??= {})[nixName] = setting.name;
      }
      if ('settings' in setting) collectSettingRenames(nixName, setting);
    }
  }

  for (const collection of [shared, vencordOnly, equicordOnly]) {
    for (const [slug, config] of Object.entries(collection)) {
      const name = config.name?.trim();
      const first = name?.charAt(0);
      if (first && first.toLowerCase() === first) lowerPluginTitles.add(slug);

      const nixName = toNixIdentifier(slug);
      const upstreamName = name || slug;
      if (nixName !== upstreamName) pluginRenames[nixName] = upstreamName;
      collectSettingRenames(nixName, config);
    }
  }

  return `${JSON.stringify(
    {
      lowerPluginTitles: [...lowerPluginTitles].sort(),
      pluginRenames: Object.fromEntries(sortedEntries(pluginRenames)),
      settingRenames: Object.fromEntries(
        sortedEntries(settingRenames).map(([plugin, settings]) => [
          plugin,
          Object.fromEntries(sortedEntries(settings)),
        ])
      ),
      upperNames: baseUpperNames,
    },
    null,
    2
  )}\n`;
}
