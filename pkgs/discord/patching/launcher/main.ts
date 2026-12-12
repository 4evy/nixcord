// Autostart and relaunch must enter the public Nix launcher
// Native code still needs the real process.execPath to find sibling files
import { bundle, type Edit } from '../bundle.ts';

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
  file,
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
const edits: Edit[] = [];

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
  const exe = one(values(autostart, 'exePath'), 'autostart executable');
  if (!Node.isCallExpression(exe) || !referenceName(exe.expression)?.endsWith('.app.getPath'))
    throw new Error(`${filename}: review changed autostart executable lookup`);
  const argument = one(exe.arguments, 'autostart executable argument');
  if (!Node.isStringLiteral(argument) || argument.text !== 'exe')
    throw new Error(`${filename}: review changed autostart executable argument`);
  const execPath = one(
    descendantsOfKind(autostart, SyntaxKind.PropertyAccessExpression).filter(
      (node) => referenceName(node) === 'process.execPath'
    ),
    'autostart executable-name reference'
  );
  edits.push({ node: exe, value: launcherLiteral }, { node: execPath, value: launcherLiteral });
}

// Host and core share this fallback. Platform handoffs have their own targets
const calls = descendantsOfKind(file, SyntaxKind.CallExpression).filter(Node.isCallExpression);
const relaunch = one(
  calls.filter((call) => {
    if (call.arguments.length !== 0) return false;
    const name = referenceName(call.expression);
    if (name !== 'app.relaunch' && !name?.endsWith('.app.relaunch')) return false;
    const fn = firstAncestor(call, SyntaxKind.FunctionDeclaration);
    return fn && Node.isFunctionDeclaration(fn) && fn.name?.text === 'relaunchThroughLauncher';
  }),
  'default app.relaunch call'
);
edits.push({
  node: relaunch,
  value: `${relaunch.expression.getText()}({ execPath: ${launcherLiteral}, args: process.argv.slice(1) })`,
});
await apply(edits);
console.log(`Patched ${kind} launcher: ${edits.length} expressions`);
