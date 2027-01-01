import type { ParseDiagnostic } from '@nixcord/domain';
import type { DiagnosticBucket, GeneratePluginOptionsDiagnosticSummary } from './params.js';

const summarizeCounts = (
  diagnostics: readonly ParseDiagnostic[],
  key: (diagnostic: ParseDiagnostic) => string | undefined,
  limit?: number
): DiagnosticBucket[] => {
  const counts = new Map<string, DiagnosticBucket>();
  for (const diagnostic of diagnostics) {
    const name = key(diagnostic);
    if (name !== undefined)
      counts.getOrInsertComputed(name, (name) => ({ name, count: 0 })).count++;
  }
  const buckets = [...counts.values()].sort(
    (left, right) => right.count - left.count || left.name.localeCompare(right.name)
  );
  return limit === undefined ? buckets : buckets.slice(0, limit);
};

export const summarizeDiagnostics = (
  diagnostics: readonly ParseDiagnostic[]
): GeneratePluginOptionsDiagnosticSummary | undefined => {
  if (diagnostics.length === 0) return undefined;

  return {
    total: diagnostics.length,
    byKind: summarizeCounts(diagnostics, (diagnostic) => diagnostic.code),
    topPlugins: summarizeCounts(diagnostics, (diagnostic) => diagnostic.pluginName, 10),
    topFiles: summarizeCounts(diagnostics, (diagnostic) => diagnostic.location?.file, 10),
  };
};
