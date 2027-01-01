import type { StaticEvaluator, StaticValue } from '@nixcord/typescript-analysis';
import { type Node, SyntaxKind, type TypeChecker } from '@nixcord/typescript-analysis';
import { isSettingsObject, storeAliases, storePath } from './store.js';
import { isActionCallback } from './targets.js';

// Keep broad execution-fallback references separate from paired read/write
// evidence, which excludes action callbacks and unrelated setting keys
export interface StoreEvidence {
  readonly read: boolean;
  readonly write: boolean;
}

const settingsUse = (node: Node, checker: TypeChecker, settingsBindings: readonly Node[]) => {
  const call = node.asKind(SyntaxKind.CallExpression);
  const property = call?.getExpression().asKind(SyntaxKind.PropertyAccessExpression);
  return property?.getName() === 'use' &&
    isSettingsObject(property.getExpression(), checker, settingsBindings)
    ? call
    : undefined;
};

export const referencesSettingsStore = (
  node: Node,
  settingKey: string,
  evaluator: StaticEvaluator,
  checker: TypeChecker,
  settingsBindings: readonly Node[]
): boolean => {
  const referencesStore = (candidate: Node): boolean => {
    const store = candidate.asKind(SyntaxKind.PropertyAccessExpression);
    if (
      store?.getName() === 'store' &&
      isSettingsObject(store.getExpression(), checker, settingsBindings)
    ) {
      // Other settings do not justify executing this component, but unresolved
      // keys and references to the whole store still need execution fallback
      const path = storePath(store.getParentOrThrow(), evaluator, checker, settingsBindings);
      return !path?.length || path[0] === settingKey;
    }
    const call = settingsUse(candidate, checker, settingsBindings);
    if (!call) return false;
    const keys = call.getArguments()[0];
    if (!keys) return true;
    const result = evaluator.evaluate(keys);
    return !result.known || !Array.isArray(result.value) || result.value.includes(settingKey);
  };
  const visit = (native: Node['native']): boolean => {
    if (
      (native.kind === SyntaxKind.PropertyAccessExpression ||
        native.kind === SyntaxKind.CallExpression) &&
      referencesStore(node.view.wrap(native))
    )
      return true;
    return Boolean(native.forEachChild(visit));
  };
  return visit(node.native);
};

export const storeEvidence = (
  node: Node,
  settingKey: string,
  evaluator: StaticEvaluator,
  checker: TypeChecker,
  settingsBindings: readonly Node[],
  bindings: ReadonlyMap<string, StaticValue> = new Map()
): StoreEvidence => {
  const aliases = storeAliases(node, evaluator, checker, settingsBindings, bindings);
  let read = false;
  let write = false;
  const visit = (native: Node['native']): true | undefined => {
    const candidate = node.view.wrap(native);
    if (isActionCallback(candidate)) return native.forEachChild(visit);

    const path = storePath(candidate, evaluator, checker, settingsBindings, bindings, aliases);
    if (path?.[0] === settingKey) {
      const assignment = candidate.getFirstAncestorByKind(SyntaxKind.BinaryExpression);
      const operator = assignment?.getOperatorToken().getKind();
      if (
        assignment &&
        (operator === SyntaxKind.EqualsToken ||
          operator === SyntaxKind.QuestionQuestionEqualsToken ||
          operator === SyntaxKind.BarBarEqualsToken) &&
        assignment.getLeft().containsRange(candidate.getStart(), candidate.getEnd())
      ) {
        write = true;
        if (operator !== SyntaxKind.EqualsToken) read = true;
      } else read = true;
    }

    const call =
      !read && native !== node.native && settingsUse(candidate, checker, settingsBindings);
    if (call) {
      const keys = call.getArguments()[0];
      if (!keys) read = true;
      else {
        const result = evaluator.evaluate(keys, bindings);
        read = result.known && Array.isArray(result.value) && result.value.includes(settingKey);
      }
    }
    return read && write ? true : native.forEachChild(visit);
  };
  visit(node.native);
  return { read, write };
};
