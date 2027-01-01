import * as v from 'valibot';

export type SettingScalar = v.InferOutput<typeof SettingScalarSchema>;

export interface SettingObject {
  readonly [key: string]: SettingValue;
}

export type SettingValue = null | SettingScalar | readonly SettingValue[] | SettingObject;

export type SettingListElement = v.InferOutput<typeof SettingListElementSchema>;
export type SettingType = v.InferOutput<typeof SettingTypeSchema>;
export type PluginSetting = v.InferOutput<typeof PluginSettingSchema>;

export interface PluginConfig {
  readonly name: string;
  readonly description?: string;
  readonly isModified?: boolean;
  readonly uiElements?: {
    readonly chatBarButtons?: readonly string[];
    readonly messagePopoverButtons?: readonly string[];
  };
  readonly settings: Readonly<Record<string, PluginSetting | PluginConfig>>;
  readonly directoryName?: string;
  readonly source?: { readonly file: string; readonly line: number };
}

// Valibot readonly only narrows the type; parsed values must also be frozen
const frozen = <S extends v.GenericSchema>(schema: S) =>
  v.pipe(
    schema,
    v.transform((value: v.InferOutput<S>) => Object.freeze(value))
  );

const SourcePositionSchema = v.pipe(v.number(), v.safeInteger(), v.gtValue(0));
const SettingScalarSchema = v.union([v.string(), v.pipe(v.number(), v.finite()), v.boolean()]);

const SettingValueSchema: v.GenericSchema<unknown, SettingValue> = v.lazy(() =>
  v.union([
    v.null(),
    SettingScalarSchema,
    v.array(SettingValueSchema),
    v.record(v.string(), SettingValueSchema),
  ])
);

const SettingListElementSchema = v.picklist(['string', 'number', 'boolean', 'attrs', 'anything']);

const SettingTypeSchema = frozen(
  v.variant('kind', [
    v.object({ kind: v.literal('boolean') }),
    v.object({ kind: v.literal('string'), nullable: v.boolean() }),
    v.object({ kind: v.literal('integer') }),
    v.object({ kind: v.literal('float') }),
    v.object({ kind: v.literal('attrs'), nullable: v.boolean() }),
    v.object({ kind: v.literal('list'), element: SettingListElementSchema }),
    v.object({
      kind: v.literal('enum'),
      values: frozen(v.array(SettingScalarSchema)),
      labels: v.optional(frozen(v.record(v.string(), v.string()))),
    }),
  ])
);

const PluginSettingSchema = frozen(
  v.object({
    name: v.string(),
    type: SettingTypeSchema,
    description: v.optional(v.string()),
    default: v.optional(SettingValueSchema),
    placeholder: v.optional(v.string()),
    hidden: v.optional(v.boolean()),
    restartNeeded: v.optional(v.boolean()),
  })
);

const PluginConfigSchema: v.GenericSchema<unknown, PluginConfig> = v.lazy(() =>
  v.object({
    name: v.string(),
    description: v.optional(v.string()),
    isModified: v.optional(v.boolean()),
    uiElements: v.optional(
      v.object({
        chatBarButtons: v.optional(v.array(v.string())),
        messagePopoverButtons: v.optional(v.array(v.string())),
      })
    ),
    settings: v.record(v.string(), v.union([PluginSettingSchema, PluginConfigSchema])),
    directoryName: v.optional(v.string()),
    source: v.optional(v.object({ file: v.string(), line: SourcePositionSchema })),
  })
);

const SettingRenameSchema = frozen(
  v.object({ pluginName: v.string(), oldSetting: v.string(), newSetting: v.string() })
);

const PluginRenameSchema = frozen(v.object({ oldName: v.string(), newName: v.string() }));

const ParseDiagnosticSchema = frozen(
  v.object({
    code: v.string(),
    severity: v.picklist(['info', 'warning', 'error']),
    stage: v.picklist(['discovery', 'evaluation', 'execution', 'normalization']),
    pluginName: v.optional(v.string()),
    settingPath: v.optional(v.string()),
    location: v.optional(
      frozen(
        v.object({ file: v.string(), line: SourcePositionSchema, column: SourcePositionSchema })
      )
    ),
    message: v.string(),
    evidence: v.optional(frozen(v.array(v.string()))),
  })
);

const PluginsSchema = frozen(v.record(v.string(), PluginConfigSchema));

export const ParsedPluginsResultSchema = frozen(
  v.object({
    vencordPlugins: PluginsSchema,
    equicordPlugins: PluginsSchema,
    settingRenames: frozen(v.array(SettingRenameSchema)),
    pluginRenames: frozen(v.array(PluginRenameSchema)),
    diagnostics: frozen(v.array(ParseDiagnosticSchema)),
  })
);

export type ParsedPluginsResult = v.InferOutput<typeof ParsedPluginsResultSchema>;
export type SettingRename = v.InferOutput<typeof SettingRenameSchema>;
export type PluginRename = v.InferOutput<typeof PluginRenameSchema>;
export type ParseDiagnostic = v.InferOutput<typeof ParseDiagnosticSchema>;

export type DeprecatedRenameEntry = {
  to: string;
  date?: string;
};

export type DeprecatedRemovalEntry = {
  date: string;
};

export type DeprecatedData = {
  renames: Record<string, DeprecatedRenameEntry>;
  removals: Record<string, DeprecatedRemovalEntry>;
  settingRenames: Record<string, Record<string, string>>;
  settingRemovals?: Record<string, Record<string, DeprecatedRemovalEntry>>;
};
