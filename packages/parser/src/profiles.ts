export type SourceKind = 'vencord' | 'equicord';

export interface SourceProfile {
  readonly pluginsDirectory: string;
  readonly entryGlobs: readonly string[];
  readonly clientSpecificPlugins: readonly string[];
  readonly apiModules: readonly string[];
  readonly apiDeclarations: Readonly<Record<string, readonly string[]>>;
  readonly optionTypes: Readonly<Record<number, OptionTypeName>>;
  readonly supportGlobs: readonly string[];
  readonly controlComponents: Readonly<Record<string, 'boolean' | 'string' | 'number' | 'enum'>>;
  readonly structuredComponentDescriptions: {
    readonly parentSuffix: string;
    readonly childTemplates: Readonly<Record<string, string>>;
  };
  readonly includeHiddenSettings: boolean;
}

export type OptionTypeName = (typeof OPTION_TYPES)[keyof typeof OPTION_TYPES];

const OPTION_TYPES = {
  0: 'STRING',
  1: 'NUMBER',
  2: 'BIGINT',
  3: 'BOOLEAN',
  4: 'SELECT',
  5: 'SLIDER',
  6: 'COMPONENT',
  7: 'CUSTOM',
} as const;

const COMMON_PROFILE = {
  // Match upstream discovery: directory indexes for ordinary plugins and files
  // in _core for required plugins. Exclude _api implementation dependencies
  entryGlobs: ['*/index.{ts,tsx}', '_core/*.{ts,tsx}'],
  // Keep separate schemas where the description names a specific client
  clientSpecificPlugins: ['Settings'],
  apiModules: ['@api/Settings', '@utils/types'],
  apiDeclarations: {
    definePlugin: ['@utils/types'],
    definePluginSettings: ['@api/Settings', '@utils/types'],
    migratePluginSetting: ['@api/Settings'],
    migratePluginSettings: ['@api/Settings'],
  },
  optionTypes: OPTION_TYPES,
  supportGlobs: [
    'src/utils/types.ts',
    'src/api/Settings.ts',
    'packages/discord-types/enums/**/*.ts',
    'src/plugins/shikiCodeblocks.desktop/api/themes.ts',
  ],
  controlComponents: {
    Checkbox: 'boolean',
    Switch: 'boolean',
    TextInput: 'string',
    TextArea: 'string',
    Slider: 'number',
    NumberInput: 'number',
    Select: 'enum',
    RadioGroup: 'enum',
    SearchableSelect: 'enum',
    FormSwitch: 'boolean',
  },
  structuredComponentDescriptions: {
    parentSuffix: ' tag',
    childTemplates: {
      text: 'Text for {parent}',
      showInChat: 'Show {parent} in messages',
      showInNotChat: 'Show {parent} in member list and profiles',
    },
  },
  includeHiddenSettings: true,
} as const;

export const SOURCE_PROFILES: Readonly<Record<SourceKind, SourceProfile>> = {
  vencord: { ...COMMON_PROFILE, pluginsDirectory: 'src/plugins' },
  equicord: { ...COMMON_PROFILE, pluginsDirectory: 'src/equicordplugins' },
};
