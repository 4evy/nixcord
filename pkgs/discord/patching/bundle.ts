import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import type * as Ast from 'typescript/ast';
import type { API as NativeAPI } from 'typescript/async';
import type * as FileSystem from 'typescript/fs';

export type Edit = {
  node: Ast.Node;
  value: string;
};

type Guard<T extends Ast.Node> = (node: Ast.Node) => node is T;

export interface Bundle extends AsyncDisposable {
  file: Ast.SourceFile;
  Node: typeof Ast;
  SyntaxKind: typeof Ast.SyntaxKind;
  one<T>(nodes: readonly T[], description: string): T;
  descendantsOfKind<T extends Ast.Node>(root: Ast.Node, matches: Guard<T>): T[];
  firstAncestor<T extends Ast.Node>(node: Ast.Node, matches: Guard<T>): T | undefined;
  referenceName(node: Ast.Node): string | undefined;
  values(root: Ast.Node, name: string): Ast.Expression[];
  rewrite(root: Ast.Node, changes: readonly Edit[]): string;
  apply(changes: readonly Edit[]): Promise<void>;
}

// Select from a native snapshot, apply source spans in one batch, then validate
// the replacement snapshot before writing anything back to the bundle
export async function bundle(nativePath: string, filename: string): Promise<Bundle> {
  // Nix supplies runtime-selected compiler modules outside the script source
  const { API }: { API: typeof NativeAPI } = await import(nativePath);
  const Node: typeof Ast = await import(resolve(dirname(nativePath), '../../ast/index.js'));
  const { createFileSystemLayer }: typeof FileSystem = await import(
    resolve(dirname(nativePath), '../fs.js')
  );
  const { SyntaxKind } = Node;
  filename = resolve(filename);
  const config = resolve(dirname(filename), '.nixcord-patch.json');
  const text = readFileSync(filename, 'utf8');
  const api = new API({ cwd: dirname(filename) });
  const fileSystem = createFileSystemLayer([
    [filename, text],
    [
      config,
      JSON.stringify({
        compilerOptions: { allowJs: true, noLib: true, noResolve: true, noEmit: true },
        files: [filename],
      }),
    ],
  ]);
  await using resources = new AsyncDisposableStack();
  resources.defer(() => api.close());
  const snapshot = resources.adopt(
    await api.createSnapshot({ openProjects: [config], fileSystem }),
    (snapshot) => snapshot.dispose()
  );
  const project = snapshot.getConfiguredProject(config)!;
  const file = (await project.program.getSourceFile(filename))!;
  async function validate(program: typeof project.program): Promise<void> {
    const diagnostics = await program.getSyntacticDiagnostics(filename);
    if (diagnostics.length)
      throw new Error(`${filename}: ${diagnostics.map((d) => d.text).join('\n')}`);
  }
  await validate(project.program);

  function one<T>(nodes: readonly T[], description: string): T {
    if (nodes.length !== 1)
      throw new Error(`${filename}: expected one ${description}, found ${nodes.length}`);
    return nodes[0];
  }
  function descendantsOfKind<T extends Ast.Node>(root: Ast.Node, matches: Guard<T>): T[] {
    const nodes: T[] = [];
    const visit = (node: Ast.Node): void => {
      node.forEachChild((child) => {
        if (matches(child)) nodes.push(child);
        visit(child);
      });
    };
    visit(root);
    return nodes;
  }
  function firstAncestor<T extends Ast.Node>(node: Ast.Node, matches: Guard<T>): T | undefined {
    for (let parent = node.parent; parent; parent = parent.parent)
      if (matches(parent)) return parent;
    return undefined;
  }
  function referenceName(node: Ast.Node): string | undefined {
    if (Node.isIdentifier(node)) return node.text;
    if (Node.isPropertyAccessExpression(node)) {
      const receiver = referenceName(node.expression);
      if (receiver !== undefined) return `${receiver}.${node.name.text}`;
    }
    return undefined;
  }
  function values(root: Ast.Node, name: string): Ast.Expression[] {
    return descendantsOfKind(root, Node.isBinaryExpression)
      .filter(
        (node) =>
          node.operatorToken.kind === SyntaxKind.EqualsToken && referenceName(node.left) === name
      )
      .map((node) => node.right);
  }
  function rewrite(root: Ast.Node, changes: readonly Edit[]): string {
    let pos = root === file ? 0 : root.getStart();
    let result = '';
    const edits =
      changes.length > 1
        ? changes.toSorted((a, b) => a.node.getStart() - b.node.getStart())
        : changes;
    for (const { node, value } of edits) {
      const start = node.getStart();
      if (start < pos || node.end > root.end)
        throw new Error(`${filename}: overlapping or out-of-bounds bundle patches`);
      result += text.slice(pos, start) + value;
      pos = node.end;
    }
    return result + text.slice(pos, root.end);
  }

  const ownedResources = resources.move();
  async function apply(changes: readonly Edit[]): Promise<void> {
    const patched = rewrite(file, changes);
    await api.runWithTemporaryFileUpdate(snapshot, filename, patched, async (replacement) => {
      await validate(replacement.getConfiguredProject(config)!.program);
    });
    writeFileSync(filename, patched);
  }
  return {
    [Symbol.asyncDispose]: () => ownedResources.disposeAsync(),
    file,
    Node,
    rewrite,
    SyntaxKind,
    values,
    one,
    referenceName,
    apply,
    descendantsOfKind,
    firstAncestor,
  };
}
