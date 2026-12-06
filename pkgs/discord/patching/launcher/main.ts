// Autostart, first-run links and relaunch must enter the public Nix launcher
// Do not change process.execPath globally: native code uses its sibling files
import type { Node as AstNode, CallExpression } from 'typescript/ast';
import { bundle, type Rule } from '../bundle.ts';

const [nativePath, platform, kind, filename, launcher] = process.argv.slice(2);
if (
  !nativePath ||
  !['linux', 'darwin'].includes(platform) ||
  !['host', 'core'].includes(kind) ||
  !filename ||
  !launcher?.startsWith('/')
) {
  throw new Error(
    'Usage: launcher/main.ts <native-api.js> <linux|darwin> <host|core> <bundle.js> <absolute-launcher>'
  );
}
await using patch = await bundle(nativePath, filename);
const {
  Node,
  SyntaxKind,
  factory,
  values,
  one,
  referenceName,
  apply,
  descendantsOfKind,
  forEachDescendant,
  firstAncestor,
  expectKind,
} = patch;
const launcherLiteral = JSON.stringify(launcher);
const executableReferences = (scope: AstNode) =>
  descendantsOfKind(scope, SyntaxKind.PropertyAccessExpression).filter(
    (node) => referenceName(node) === 'process.execPath'
  );
const autostart = () =>
  factory(
    (node) =>
      forEachDescendant(node, (child) =>
        Node.isTemplateTail(child) && child.text.includes('X-GNOME-Autostart-enabled=true')
          ? true
          : undefined
      ) === true,
    'Linux autostart factory'
  );
const firstRun = () =>
  factory(
    (node) =>
      values(node, 'exports.performFirstRunTasks').length > 0 &&
      descendantsOfKind(node, SyntaxKind.CallExpression)
        .filter(Node.isCallExpression)
        .some((child) => referenceName(child.expression)?.endsWith('.symlinkSync')),
    'Linux first-run factory'
  );
const hostRules: Rule[] = [
  {
    name: 'autostart executable',
    scope: autostart,
    select: (scope) => values(scope, 'exePath'),
    expected: 1,
    replacement: (node) => {
      const call = expectKind(node, SyntaxKind.CallExpression) as CallExpression;
      const argument = one(call.arguments, 'autostart executable argument');
      if (
        !referenceName(call.expression)?.endsWith('.app.getPath') ||
        !Node.isStringLiteral(argument) ||
        argument.text !== 'exe'
      ) {
        throw new Error(`${filename}: review changed autostart executable lookup`);
      }
      return launcherLiteral;
    },
  },
  {
    name: 'autostart executable-name reference',
    scope: autostart,
    select: executableReferences,
    expected: 1,
    replacement: launcherLiteral,
  },
  {
    name: 'first-run executable references',
    scope: firstRun,
    select: executableReferences,
    expected: 2,
    replacement: launcherLiteral,
  },
];
function isWindowsRelaunch(call: CallExpression): boolean {
  const [options] = call.arguments;
  if (call.arguments.length !== 1 || !Node.isObjectLiteralExpression(options)) return false;
  const execPath = options.properties.find(
    (property) => Node.isPropertyAssignment(property) && referenceName(property.name) === 'execPath'
  );
  if (!execPath || !Node.isPropertyAssignment(execPath)) return false;
  const value = execPath.initializer;
  if (!Node.isPropertyAccessExpression(value) || value.name.text !== 'executable') return false;
  const binding = value.expression;
  if (!Node.isIdentifier(binding)) return false;

  const block = firstAncestor(call, SyntaxKind.Block);
  return (
    block !== undefined &&
    Node.isBlock(block) &&
    block.statements.some(
      (statement) =>
        Node.isVariableStatement(statement) &&
        statement.declarationList.declarations.some(({ name, initializer }) => {
          if (referenceName(name) !== binding.text || !initializer) return false;
          const restart = Node.isConditionalExpression(initializer)
            ? initializer.whenTrue
            : initializer;
          return (
            Node.isCallExpression(restart) &&
            referenceName(restart.expression) === 'windowsLauncherRestart'
          );
        })
    )
  );
}

// Leave platform-specific launchers alone; route the Linux fallback and direct
// relaunches through the Nix launcher
const relaunch: Rule = {
  name: 'app.relaunch calls',
  select: (scope) =>
    descendantsOfKind(scope, SyntaxKind.CallExpression)
      .filter(Node.isCallExpression)
      .filter((node) => {
        const name = referenceName(node.expression);
        if (name !== 'app.relaunch' && !name?.endsWith('.app.relaunch')) return false;
        const fn = firstAncestor(node, SyntaxKind.FunctionDeclaration);
        if (fn && Node.isFunctionDeclaration(fn) && fn.name?.text === 'relaunchMacOSLauncher')
          return false;
        return !isWindowsRelaunch(node);
      }),
  expected: 'nonempty',
  replacement: (node) => {
    const call = expectKind(node, SyntaxKind.CallExpression) as CallExpression;
    if (call.arguments.length) throw new Error(`${filename}: review new app.relaunch options`);
    return `${call.expression.getText()}({ execPath: ${launcherLiteral}, args: process.argv.slice(1) })`;
  },
};
// The Darwin host ships the Linux factories but never dispatches to them
const count = await apply([
  ...(platform === 'linux' && kind === 'host' ? hostRules : []),
  relaunch,
]);
console.log(`Patched ${kind} launcher: ${count} expressions`);
