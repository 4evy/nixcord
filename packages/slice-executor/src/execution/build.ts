import {
  type Node,
  resolvedDeclaration,
  SyntaxKind,
  type TypeChecker,
} from '@nixcord/typescript-analysis';
import type { SliceExecutionOptions, SliceExecutionResult } from '../types/types.js';
import {
  bindingTarget,
  declarationKey,
  directTopLevelBindingName,
  exportedNames,
  importBindingsFor,
  isWithinRoot,
  localDeclarationName,
  resolvedComponentTarget,
  topLevelDeclaration,
} from './bindings.js';
import { componentExpressionText, executableText, uniqueNameFactory } from './source.js';

// Build source-isolated module factories before the runner receives any code
export async function buildSlice(
  root: Node,
  checker: TypeChecker,
  options: Required<
    Pick<SliceExecutionOptions, 'allowedRoot' | 'maxDeclarations' | 'maxSourceBytes'>
  >
): Promise<{ code: string; evidence: string[] } | SliceExecutionResult> {
  const resolvedTarget = resolvedComponentTarget(root, checker);
  const target = isWithinRoot(resolvedTarget.getSourceFile().getFilePath(), options.allowedRoot)
    ? resolvedTarget
    : root;
  const declarations: Node[] = [];
  const declarationKeys = new Set<string>();
  const enclosingBindings = new Set<string>();
  const identifiers = new Map<Node, Node[]>();
  const enclosingVariable = target.getFirstAncestorByKind(SyntaxKind.VariableDeclaration);
  if (enclosingVariable?.getVariableStatement()?.getParent()?.isKind(SyntaxKind.SourceFile)) {
    const name = enclosingVariable.getNameNode();
    if (name.isKind(SyntaxKind.Identifier)) enclosingBindings.add(name.getText());
  }

  const visit = (node: Node): boolean => {
    // Reuse this traversal for generated names and module imports
    const references = node.isKind(SyntaxKind.Identifier)
      ? [node]
      : node.getDescendantsOfKind(SyntaxKind.Identifier);
    identifiers.set(node, references);
    for (const identifier of references) {
      const declaration = resolvedDeclaration(identifier, checker);
      if (
        !declaration ||
        !isWithinRoot(declaration.getSourceFile().getFilePath(), options.allowedRoot)
      )
        continue;
      if (
        declaration.isKind(SyntaxKind.InterfaceDeclaration) ||
        declaration.isKind(SyntaxKind.TypeAliasDeclaration)
      )
        continue;
      const topLevel = topLevelDeclaration(declaration);
      if (!topLevel) continue;
      if (
        topLevel.getSourceFile() === target.getSourceFile() &&
        topLevel.containsRange(target.getStart(), target.getEnd())
      ) {
        const bindingName =
          declaration === target ? undefined : directTopLevelBindingName(declaration);
        if (bindingName) enclosingBindings.add(bindingName);
        continue;
      }
      const key = declarationKey(topLevel);
      if (declarationKeys.has(key)) continue;
      declarationKeys.add(key);
      if (!visit(topLevel)) return false;
      declarations.push(topLevel);
      if (declarations.length > options.maxDeclarations) return false;
    }
    return true;
  };

  if (!visit(target)) {
    return {
      ok: false,
      code: 'execution-limit',
      message: `dependency slice exceeded ${options.maxDeclarations} declarations`,
      evidence: [],
    };
  }

  const uniqueName = uniqueNameFactory(identifiers.values().flatMap((nodes) => nodes));
  const factoriesName = uniqueName('__sliceFactories');
  const cacheName = uniqueName('__sliceCache');
  const requireName = uniqueName('__sliceRequire');
  const exportsParameter = uniqueName('__sliceExports');
  const requireParameter = uniqueName('__sliceImport');
  const targetName = uniqueName('__sliceTarget');
  const targetExport = uniqueName('__sliceTargetExport');

  const moduleNodes = Map.groupBy(declarations, (node) => node.getSourceFile().getFilePath());
  const targetPath = target.getSourceFile().getFilePath();
  moduleNodes.getOrInsertComputed(targetPath, () => []);
  const defaultNames = new Map<string, string>();
  for (const declaration of declarations) {
    if (declaration.isKind(SyntaxKind.ExportAssignment))
      defaultNames.set(declarationKey(declaration), uniqueName('__sliceDefault'));
  }

  const lines = [
    `const ${factoriesName} = Object.create(null);`,
    `const ${cacheName} = Object.create(null);`,
    `const ${requireName} = id => {`,
    `  if (Object.hasOwn(${cacheName}, id)) return ${cacheName}[id];`,
    `  const value = Object.create(null);`,
    `  ${cacheName}[id] = value;`,
    `  ${factoriesName}[id](value, ${requireName});`,
    `  return value;`,
    `};`,
  ];

  const targetInitializer = target.isKind(SyntaxKind.VariableDeclaration)
    ? target.getInitializer()
    : target;
  const targetCanBeInitializedBeforeImports =
    targetInitializer?.isKind(SyntaxKind.ArrowFunction) ||
    targetInitializer?.isKind(SyntaxKind.FunctionExpression) ||
    target.isKind(SyntaxKind.FunctionDeclaration) ||
    target.isKind(SyntaxKind.MethodDeclaration);

  const modules = new Map(
    [...moduleNodes]
      .sort(([left], [right]) => left.localeCompare(right))
      .values()
      .map(([path, selected], index) => {
        const sourceFile = selected[0]?.getSourceFile() ?? target.getSourceFile();
        const exports = exportedNames(sourceFile, declarationKeys, defaultNames, checker);
        return [path, { id: String(index), selected, sourceFile, exports }] as const;
      })
  );
  for (const { id: moduleId, selected, sourceFile, exports } of modules.values()) {
    const isTargetModule = sourceFile === target.getSourceFile();
    const nodesForImports = isTargetModule ? [...selected, target] : selected;
    const imports = nodesForImports.values().flatMap((node) => identifiers.get(node)!);
    const importLines = importBindingsFor(imports, checker)
      .filter((binding) => binding.localName !== 'React')
      .map((binding) => {
        const declaredTarget = bindingTarget(binding, checker);
        const moduleSource = binding.declaration.getModuleSpecifierSourceFile();
        const targetSource =
          binding.importedName === '*'
            ? moduleSource
            : (declaredTarget?.getSourceFile() ?? moduleSource);
        const imported = targetSource && modules.get(targetSource.getFilePath());
        if (imported) {
          if (binding.importedName === '*')
            return `const ${binding.localName} = ${requireParameter}(${JSON.stringify(imported.id)});`;
          const targetLocalName = declaredTarget
            ? localDeclarationName(declaredTarget, defaultNames)
            : undefined;
          const exportName =
            imported.exports
              .entries()
              .find(
                ([name, localName]) =>
                  name === binding.importedName || localName === targetLocalName
              )?.[0] ?? binding.importedName;
          return `const ${binding.localName} = ${requireParameter}(${JSON.stringify(imported.id)})[${JSON.stringify(exportName)}];`;
        }
        return `const ${binding.localName} = __runtime.importValue(${JSON.stringify(binding.moduleName)}, ${JSON.stringify(binding.importedName)}, ${JSON.stringify(binding.localName)});`;
      });
    const declarationLines = await Promise.all(
      selected.map((declaration) =>
        executableText(
          declaration,
          defaultNames.get(declarationKey(declaration)) ?? '__unusedDefault'
        )
      )
    );
    const exportLines = Array.from(
      exports,
      ([exportName, localName]) =>
        `${exportsParameter}[${JSON.stringify(exportName)}] = ${localName};`
    );
    const targetLocalName = isTargetModule ? localDeclarationName(target, defaultNames) : undefined;
    const targetTopLevel = isTargetModule ? topLevelDeclaration(target) : undefined;
    const targetExports = targetTopLevel
      ? exportedNames(sourceFile, new Set([declarationKey(targetTopLevel)]), defaultNames, checker)
      : new Map<string, string>();
    const targetLines = isTargetModule
      ? [
          `const ${targetName} = (${await componentExpressionText(target)});`,
          ...(targetLocalName && targetLocalName !== targetName
            ? [`const ${targetLocalName} = ${targetName};`]
            : []),
          ...targetExports
            .keys()
            .map(
              (exportName) => `${exportsParameter}[${JSON.stringify(exportName)}] = ${targetName};`
            ),
          `${exportsParameter}[${JSON.stringify(targetExport)}] = ${targetName};`,
        ]
      : [];
    const bindings = isTargetModule
      ? [...enclosingBindings].sort((left, right) => left.localeCompare(right))
      : [];
    lines.push(
      `${factoriesName}[${JSON.stringify(moduleId)}] = (${exportsParameter}, ${requireParameter}) => {`,
      ...[
        ...(targetCanBeInitializedBeforeImports ? targetLines : []),
        ...bindings.map(
          (name) => `const ${name} = __runtime.importValue("", "", ${JSON.stringify(name)});`
        ),
        ...bindings.map((name) => `${exportsParameter}[${JSON.stringify(name)}] = ${name};`),
        ...importLines,
        ...(!targetCanBeInitializedBeforeImports ? targetLines : []),
        ...declarationLines,
        ...exportLines,
      ].map((line) => `  ${line}`),
      `};`
    );
  }

  const rootModuleId = modules.get(targetPath)!.id;
  lines.push(
    `return __runtime.run(${requireName}(${JSON.stringify(rootModuleId)})[${JSON.stringify(targetExport)}]);`
  );
  const code = lines.join('\n');
  if (Buffer.byteLength(code) > options.maxSourceBytes) {
    return {
      ok: false,
      code: 'execution-limit',
      message: `dependency slice exceeded ${options.maxSourceBytes} source bytes`,
      evidence: [],
    };
  }
  return {
    code,
    evidence: declarations.map(
      (declaration) =>
        `${declaration.getSourceFile().getFilePath()}:${declaration.getStartLineNumber()}`
    ),
  };
}
