import { deepmergeCustom } from 'deepmerge-ts';
import { Predicate, Record } from 'effect';
import fse from 'fs-extra';
import { type CategorySchemas, PLUGIN_CATEGORIES } from './runner/outputs.js';

const merge = deepmergeCustom({ mergeArrays: false, filterValues: false });

const selectApplicableCommonPluginOverride = (
  pluginOverride: unknown,
  generatedPlugin: unknown
): unknown => {
  if (!Predicate.isObject(generatedPlugin) || !Predicate.isObject(pluginOverride))
    return pluginOverride;

  const { settings, ...result } = pluginOverride;
  if (!Predicate.isObject(settings)) return pluginOverride;
  if (!Predicate.isObject(generatedPlugin.settings)) return undefined;

  const applicable = Record.intersection(settings, generatedPlugin.settings, (value) => value);
  if (!Record.isEmptyRecord(applicable)) result.settings = applicable;
  return Record.isEmptyRecord(result) ? undefined : result;
};

export const applyPluginOverrides = async (
  overridesPath: string,
  schemas: CategorySchemas
): Promise<CategorySchemas> => {
  const overrides: unknown = await fse.readJson(overridesPath);
  if (!Predicate.isObject(overrides)) {
    throw new TypeError(`Plugin overrides must be a JSON object: ${overridesPath}`);
  }

  const commonOverride = overrides.all;
  if (commonOverride !== undefined && !Predicate.isObject(commonOverride)) {
    throw new TypeError('Plugin overrides category must be a JSON object: all');
  }

  const result = { ...schemas };
  for (const category of Record.keys(PLUGIN_CATEGORIES)) {
    const override = overrides[category];
    if (override === undefined && commonOverride === undefined) continue;
    if (override !== undefined && !Predicate.isObject(override)) {
      throw new TypeError(`Plugin overrides category must be a JSON object: ${category}`);
    }

    const generated = schemas[category];

    const common =
      commonOverride &&
      Record.intersection(commonOverride, generated, selectApplicableCommonPluginOverride);
    const withCommonOverride = common
      ? merge(generated, Record.filter(common, Predicate.isNotUndefined))
      : generated;
    const merged =
      override === undefined ? withCommonOverride : merge(withCommonOverride, override);
    result[category] = merged as CategorySchemas[typeof category];
  }
  return result;
};
