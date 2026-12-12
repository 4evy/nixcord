// Autostart and relaunch must enter the public Nix launcher
// Native code still needs the real process.execPath to find sibling files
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
} = patch;
const launcherLiteral = JSON.stringify(launcher);
const rules: Rule[] = [];

// First-run symlinks are only created when the stock updater is enabled
if (platform === 'linux' && kind === 'host') {
  const autostart = factory(
    (node) =>
      forEachDescendant(node, (child) =>
        Node.isTemplateTail(child) && child.text.includes('X-GNOME-Autostart-enabled=true')
          ? true
          : undefined
      ) === true,
    'Linux autostart factory'
  );
  rules.push(
    {
      name: 'autostart executable',
      select: () => values(autostart, 'exePath'),
      expected: 1,
      replacement: (node) => {
        if (
          !Node.isCallExpression(node) ||
          !referenceName(node.expression)?.endsWith('.app.getPath')
        )
          throw new Error(`${filename}: review changed autostart executable lookup`);
        const argument = one(node.arguments, 'autostart executable argument');
        if (!Node.isStringLiteral(argument) || argument.text !== 'exe')
          throw new Error(`${filename}: review changed autostart executable argument`);
        return launcherLiteral;
      },
    },
    {
      name: 'autostart executable-name reference',
      select: () =>
        descendantsOfKind(autostart, SyntaxKind.PropertyAccessExpression).filter(
          (node) => referenceName(node) === 'process.execPath'
        ),
      expected: 1,
      replacement: launcherLiteral,
    }
  );
}

// Host and core share this fallback. Platform handoffs have their own targets
rules.push({
  name: 'default app.relaunch call',
  select: (scope) =>
    descendantsOfKind(scope, SyntaxKind.CallExpression)
      .filter(Node.isCallExpression)
      .filter((call) => {
        const name = referenceName(call.expression);
        if (name !== 'app.relaunch' && !name?.endsWith('.app.relaunch')) return false;
        const fn = firstAncestor(call, SyntaxKind.FunctionDeclaration);
        return (
          call.arguments.length === 0 &&
          fn &&
          Node.isFunctionDeclaration(fn) &&
          fn.name?.text === 'relaunchThroughLauncher'
        );
      }),
  expected: 1,
  replacement: (node) => {
    if (!Node.isCallExpression(node)) throw new Error('Expected relaunch call');
    return `${node.expression.getText()}({ execPath: ${launcherLiteral}, args: process.argv.slice(1) })`;
  },
});
const count = await apply(rules);
console.log(`Patched ${kind} launcher: ${count} expressions`);
