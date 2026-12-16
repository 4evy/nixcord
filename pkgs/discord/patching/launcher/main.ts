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

const calls = descendantsOfKind(file, SyntaxKind.CallExpression).filter(Node.isCallExpression);
if (platform === 'darwin' && kind === 'core') {
  // Without an updater these imports fall back to writable module_data
  // Resolve them beside discord_desktop_core/core.asar instead
  for (const [name, count] of Object.entries({
    discord_intents: 1,
    discord_notifications: 1,
    discord_webauthn: 2,
  })) {
    const lookups = calls.filter((call) => {
      const [root, module] = call.arguments;
      return (
        call.arguments.length === 2 &&
        referenceName(call.expression)?.endsWith('.join') &&
        referenceName(root) === 'moduleDataPath' &&
        Node.isStringLiteral(module) &&
        module.text === name
      );
    });
    if (lookups.length !== count) throw new Error(`${filename}: review changed ${name} paths`);
    for (const call of lookups)
      edits.push({ node: call.arguments[0], value: '__dirname, "..", ".."' });
  }
}

if (kind === 'host') {
  // Electron reads the last value for each switch after startup scripts run
  // The Windows fullscreen branch already merges its own enable-features
  const switches = calls.filter((call) => {
    const name = referenceName(call.expression);
    return (
      name === 'app.commandLine.appendSwitch' || name?.endsWith('.app.commandLine.appendSwitch')
    );
  });
  for (const flag of ['enable-features', 'disable-features']) {
    const call = one(
      switches.filter(({ arguments: args }) => {
        const [name, value] = args;
        if (args.length !== 2 || !Node.isStringLiteral(name) || name.text !== flag) return false;
        if (flag === 'enable-features') return Node.isStringLiteral(value);
        return (
          Node.isCallExpression(value) &&
          Node.isPropertyAccessExpression(value.expression) &&
          Node.isIdentifier(value.expression.expression) &&
          value.expression.name.text === 'join' &&
          value.arguments.length === 1 &&
          Node.isStringLiteral(value.arguments[0]) &&
          value.arguments[0].text === ','
        );
      }),
      `stock --${flag} assignment`
    );
    if (!Node.isPropertyAccessExpression(call.expression))
      throw new Error(`${filename}: expected commandLine.appendSwitch`);
    const commandLine = call.expression.expression.getText();
    const [name, value] = call.arguments;
    edits.push({
      node: value,
      value: `[${commandLine}.getSwitchValue(${name.getText()}), ${value.getText()}].filter(Boolean).join(",")`,
    });
  }
}

// Host and core share this fallback. Platform handoffs have their own targets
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
