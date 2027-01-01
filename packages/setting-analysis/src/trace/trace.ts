import type { StaticValue } from '@nixcord/typescript-analysis';
import {
  type Node,
  StaticEvaluator,
  SyntaxKind,
  type TypeChecker,
} from '@nixcord/typescript-analysis';
import { CONTROL_KINDS, jsxControl } from './controls.js';
import { forEachNestedDefaults, storeDefault } from './defaults.js';
import { referencesSettingsStore, storeEvidence } from './evidence.js';
import { collectTargets } from './targets.js';

export interface ComponentControlEvidence {
  readonly component: string;
  readonly kind: 'boolean' | 'string' | 'number' | 'enum';
  readonly values?: readonly (string | number | boolean)[];
}

export interface ComponentTrace {
  readonly persistent: boolean;
  // Includes the current setting, unresolved keys, and whole-store access
  readonly storeReferenced: boolean;
  readonly hasDefault: boolean;
  readonly defaultValue?: StaticValue;
  readonly nestedDefaults?: Readonly<Record<string, StaticValue>>;
  readonly nestedLabels?: Readonly<Record<string, string>>;
  readonly controls: readonly ComponentControlEvidence[];
  readonly evidence: readonly string[];
}

function storeFacts(
  roots: readonly Node[],
  settingKey: string,
  checker: TypeChecker,
  evaluator: StaticEvaluator,
  settingsBindings: readonly Node[],
  bindings?: ReadonlyMap<string, StaticValue>
): Omit<ComponentTrace, 'controls'> {
  let read = false;
  let write = false;
  for (const root of roots) {
    const evidence = storeEvidence(
      root,
      settingKey,
      evaluator,
      checker,
      settingsBindings,
      bindings
    );
    read ||= evidence.read;
    write ||= evidence.write;
    if (read && write) break;
  }
  const persistent = read && write;
  return {
    persistent,
    storeReferenced: roots.some((root) =>
      referencesSettingsStore(root, settingKey, evaluator, checker, settingsBindings)
    ),
    ...storeDefault(roots, settingKey, evaluator, checker, settingsBindings, true),
    evidence: persistent ? [`settings.store.${settingKey} has paired read/write evidence`] : [],
  };
}

export function traceStoreSetting(
  roots: readonly Node[],
  settingKey: string,
  checker: TypeChecker,
  evaluator: StaticEvaluator,
  settingsBindings: readonly Node[] = []
): ComponentTrace {
  return { ...storeFacts(roots, settingKey, checker, evaluator, settingsBindings), controls: [] };
}

export function traceComponentSetting(
  component: Node,
  settingKey: string,
  checker: TypeChecker,
  evaluator = new StaticEvaluator(checker),
  controlKinds: Readonly<Record<string, ComponentControlEvidence['kind']>> = CONTROL_KINDS,
  allowedRoot?: string,
  settingsBindings: readonly Node[] = []
): ComponentTrace {
  const targets = collectTargets(component, checker, allowedRoot);
  const uniqueControls = new Map<string, ComponentControlEvidence>();
  const nestedDefaults: Record<string, StaticValue> = {};
  const nestedLabels: Record<string, string> = {};
  for (const target of targets) {
    for (const jsx of [
      target,
      ...target.getDescendantsOfKind(SyntaxKind.JsxSelfClosingElement),
      ...target.getDescendantsOfKind(SyntaxKind.JsxOpeningElement),
    ]) {
      const control = jsxControl(
        jsx,
        settingKey,
        evaluator,
        checker,
        settingsBindings,
        false,
        false,
        controlKinds
      );
      if (control) uniqueControls.getOrInsert(JSON.stringify(control), control);
    }
    const nested = forEachNestedDefaults(target, settingKey, evaluator, checker, settingsBindings);
    Object.assign(nestedDefaults, nested.defaults);
    Object.assign(nestedLabels, nested.labels);
  }
  const controls = [...uniqueControls.values()];
  const hasNestedDefaults = Object.keys(nestedDefaults).length > 0;
  const hasLiteralKey = targets.some((target) => {
    const calls = target.getDescendantsOfKind(SyntaxKind.CallExpression);
    if (target.isKind(SyntaxKind.CallExpression)) calls.unshift(target);
    return calls.some((call) =>
      call.getArguments().some((argument) => {
        const value = evaluator.evaluate(argument);
        return value.known && value.value === settingKey;
      })
    );
  });
  const dynamicBindings = new Map<string, StaticValue>();
  if (hasLiteralKey) {
    for (const target of targets) {
      for (const access of target.getDescendantsOfKind(SyntaxKind.ElementAccessExpression)) {
        if (access.getExpression().getText() !== 'settings.store') continue;
        const argument = access.getArgumentExpression();
        if (argument?.isKind(SyntaxKind.Identifier))
          dynamicBindings.set(argument.getText(), settingKey);
      }
    }
  }
  const store = storeFacts(
    targets,
    settingKey,
    checker,
    evaluator,
    settingsBindings,
    dynamicBindings
  );
  return {
    ...store,
    persistent: store.persistent || controls.length > 0 || hasNestedDefaults,
    ...(hasNestedDefaults ? { nestedDefaults } : {}),
    ...(Object.keys(nestedLabels).length ? { nestedLabels } : {}),
    controls,
    evidence: [
      ...store.evidence,
      ...controls.map((control) => `${control.component} binds the setting`),
      ...(hasNestedDefaults ? ['component initializes nested store values'] : []),
    ],
  };
}
