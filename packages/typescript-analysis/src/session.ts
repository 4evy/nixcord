import { existsSync } from 'node:fs';
import { resolve } from 'node:path';
import * as ast from '@typescript/native/ast';
import { API, type Symbol as NativeSymbol, type Project } from '@typescript/native/async';
import { createFileSystemLayer } from '@typescript/native/fs';
import { Effect } from 'effect';
import { AstView, Symbol as BoundSymbol, type Node, type SourceFile, TypeChecker } from './ast.js';
import { forEachDescendant, resolveDeclarations } from './nodes.js';

export interface AnalysisSessionOptions {
  readonly rootPath: string;
  readonly filePaths: readonly string[];
  readonly tsConfigPath?: string;
  readonly resolveBindings?: boolean;
  readonly sources?: Readonly<Record<string, string>>;
  /** Workspace package names and source directories, relative to rootPath */
  readonly workspacePackages?: Readonly<Record<string, string>>;
}

export interface AnalysisSession extends AsyncDisposable {
  readonly rootPath: string;
  readonly project: Project;
  readonly checker: TypeChecker;
  readonly sourceFiles: readonly SourceFile[];
  getSourceFile(filePath: string): SourceFile | undefined;
  dispose(): Promise<void>;
  [Symbol.asyncDispose](): Promise<void>;
}

const forEachConcurrent = <T>(
  items: Iterable<T>,
  action: (item: T, index: number) => Promise<void>
): Promise<void> =>
  Effect.runPromise(
    Effect.forEach(
      items,
      (item, index) =>
        Effect.tryPromise({ try: () => action(item, index), catch: (cause) => cause }),
      { concurrency: 16, discard: true }
    )
  );

// Batch binding queries once per file; recursive evaluation then reads immutable
// local facts rather than making an IPC request for every identifier visit
const prepareBindings = async (
  project: Project,
  view: AstView,
  files: Map<string, SourceFile>
): Promise<void> => {
  // Cache interned symbol objects because native symbol IDs are file-scoped
  const symbols = new WeakMap<NativeSymbol, Promise<BoundSymbol>>();
  const pending = [...files.values()];
  const remember = (native: ast.Node): Node => {
    const source = native.getSourceFile();
    if (!files.has(source.fileName)) {
      const file = view.wrap(source);
      files.set(source.fileName, file);
      if (!source.isDeclarationFile) pending.push(file);
    }
    return view.wrap(native);
  };
  const bind = (native: NativeSymbol): Promise<BoundSymbol> =>
    symbols.getOrInsertComputed(native, bindSymbol);
  async function bindSymbol(native: NativeSymbol): Promise<BoundSymbol> {
    const symbol = new BoundSymbol(native);
    symbol.declarations = await resolveDeclarations(native, remember);
    const value = await native.valueDeclaration?.resolve();
    if (value) symbol.valueDeclaration = remember(value);
    if (symbol.isAlias()) {
      const alias = await project.checker.getAliasedSymbol(native);
      if (alias !== native) symbol.alias = await bind(alias);
    }
    return symbol;
  }
  // Iteration includes files appended by remember, once per source path
  for (const file of pending) {
    const references: ast.Node[] = [];
    const shorthands: ast.ShorthandPropertyAssignment[] = [];
    const members: ast.EnumMember[] = [];
    forEachDescendant(file.native, (node) => {
      if (ast.isIdentifier(node) || ast.isPropertyAccessExpression(node)) references.push(node);
      else if (ast.isShorthandPropertyAssignment(node)) shorthands.push(node);
      else if (ast.isEnumMember(node)) members.push(node);
    });
    for (let offset = 0; offset < references.length; offset += 512) {
      const batch = references.slice(offset, offset + 512);
      const found = await project.checker.getSymbolAtLocation(batch);
      await forEachConcurrent(batch, async (node, index) => {
        const symbol = found[index];
        if (symbol) view.symbols.set(node, await bind(symbol));
      });
    }
    await forEachConcurrent(shorthands, async (node) => {
      const symbol = await project.checker.getShorthandAssignmentValueSymbol(node);
      if (symbol) view.shorthands.set(node, await bind(symbol));
    });
    await forEachConcurrent(members, async (node) => {
      const value = await project.checker.getConstantValue(node);
      if (value !== undefined) view.constants.set(node, value);
    });
    const imports = file.getImportDeclarations();
    for (let offset = 0; offset < imports.length; offset += 512) {
      const batch = imports.slice(offset, offset + 512);
      const modules = await project.checker.getSymbolAtLocation(
        batch.map((node) => node.native.moduleSpecifier)
      );
      await forEachConcurrent(batch, async (node, index) => {
        const module = modules[index];
        if (!module) return;
        const bound = await bind(module);
        const source = bound.declarations.find((n) => n.isKind(ast.SyntaxKind.SourceFile));
        if (source) view.modules.set(node.native, source);
      });
    }
    const module = await project.checker.getSymbolAtLocation(file.native);
    if (module) {
      const exports = await project.checker.getExportsOfModule(module);
      const entries = new Map<string, Node[]>();
      await forEachConcurrent(exports, async (native) => {
        const symbol = await bind(native);
        entries.set(native.name, (symbol.alias ?? symbol).declarations);
      });
      view.exports.set(file.native, entries);
    }
  }
};

export async function createAnalysisSession(
  options: AnalysisSessionOptions
): Promise<AnalysisSession> {
  const rootPath = resolve(options.rootPath);
  const filePaths = [...new Set(options.filePaths.map((path) => resolve(path)))].sort();
  const config = resolve(rootPath, '.nixcord-analysis.json');
  const tsConfig = options.tsConfigPath && resolve(options.tsConfigPath);
  const sources: Record<string, string> = {};
  for (const [path, text] of Object.entries(options.sources ?? {})) sources[resolve(path)] = text;
  const symlinks = Object.fromEntries(
    Object.entries(options.workspacePackages ?? {}).flatMap(([name, directory]) => {
      const target = resolve(rootPath, directory);
      return existsSync(target)
        ? [[resolve(rootPath, 'node_modules', name), { target, host: true }]]
        : [];
    })
  );
  // TypeScript 7.1 layers virtual sources over the host filesystem per snapshot
  sources[config] = JSON.stringify({
    ...(tsConfig && existsSync(tsConfig) ? { extends: tsConfig } : {}),
    compilerOptions: {
      target: 'ES2022',
      module: 'ESNext',
      moduleResolution: 'Bundler',
      jsx: 'react',
      allowJs: true,
      skipLibCheck: true,
      noEmit: true,
    },
    files: filePaths,
    include: [],
  });
  const virtual = createFileSystemLayer(Object.entries(sources), { symlinks });
  await using resources = new AsyncDisposableStack();
  const api = resources.use(new API({ cwd: rootPath }));
  const snapshot = resources.use(
    await api.createSnapshot({ openProjects: [config], fileSystem: virtual })
  );
  const project = snapshot.getConfiguredProject(config);
  if (!project) throw new Error(`Native TypeScript did not open ${config}`);
  const view = new AstView();
  view.printNode = (node) => api.printer.printNode(node);
  const files = new Map<string, SourceFile>();
  await forEachConcurrent(filePaths, async (path) => {
    const file = await project.program.getSourceFile(path);
    if (file) files.set(file.fileName, view.wrap(file));
  });
  if (options.resolveBindings !== false) await prepareBindings(project, view, files);
  await forEachConcurrent(files.values(), async (file) => {
    if (await project.program.isSourceFileDefaultLibrary(file.native))
      view.defaultLibraries.add(file.getFilePath());
  });
  const ownedResources = resources.move();
  const dispose = () => ownedResources.disposeAsync();
  return Object.freeze({
    rootPath,
    project,
    checker: new TypeChecker(project.checker, view),
    sourceFiles: Object.freeze(
      files
        .values()
        .filter((file) => !file.isDeclarationFile())
        .toArray()
        .sort((a, b) => a.getFilePath().localeCompare(b.getFilePath()))
    ),
    getSourceFile: (path: string) => files.get(resolve(path)),
    dispose,
    [Symbol.asyncDispose]: dispose,
  });
}
