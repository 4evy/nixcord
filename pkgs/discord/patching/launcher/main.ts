// Autostart and relaunch must enter the public Nix launcher
// Native code still needs the real process.execPath to find sibling files
import { readdirSync } from 'node:fs';
import { type Bundle, bundle, type Edit } from '../bundle.ts';

if (import.meta.main) {
  const [nativePath, platform, kind, filename, launcher, modulesDir] = process.argv.slice(2);
  if (
    !nativePath ||
    !['linux', 'darwin'].includes(platform) ||
    !['host', 'core'].includes(kind) ||
    !filename ||
    (launcher !== '--build-info' && !launcher?.startsWith('/'))
  ) {
    throw new Error(
      'Usage: launcher/main.ts <native-api.js> <linux|darwin> <host|core> <bundle.js> <absolute-launcher|--build-info> [modules-dir]'
    );
  }
  await using patch = await bundle(nativePath, filename);
  const edits = launcherEdits(patch, platform, kind, launcher, modulesDir);
  await patch.apply(edits);
  console.log(`Patched ${kind} launcher: ${edits.length} expressions`);
}

export function launcherEdits(
  patch: Bundle,
  platform: string,
  kind: string,
  launcher: string,
  modulesDir?: string
): Edit[] {
  const { file, Node, SyntaxKind, one, referenceName, descendantsOfKind, firstAncestor } = patch;
  const filename = file.fileName;
  // The staged archives are shared by launchers with different store paths
  const launcherLiteral =
    launcher === '--build-info'
      ? 'require(require("node:path").join(process.resourcesPath, "build_info.json")).launcherPath'
      : JSON.stringify(launcher);
  const edits: Edit[] = [];

  if (platform === 'linux' && kind === 'host') {
    // Discord takes Exec and Icon from the wrapper hint, but still derives Name
    // from the hidden executable behind makeShellWrapper
    const hint = one(
      descendantsOfKind(file, Node.isPropertyAccessExpression).filter(
        (node) =>
          node.name.text === 'DISCORD_LAUNCHER_PATH' &&
          referenceName(node.expression) === 'process.env'
      ),
      'autostart launcher hint'
    );
    const autostart = firstAncestor(hint, Node.isMethodDeclaration);
    if (!autostart) throw new Error(`${filename}: missing Linux autostart factory`);
    const basename = one(
      descendantsOfKind(autostart, Node.isCallExpression).filter(
        (call) =>
          referenceName(call.expression)?.endsWith('.basename') &&
          referenceName(call.arguments[0]) === 'process.execPath'
      ),
      'autostart executable name'
    );
    edits.push({ node: basename.arguments[0], value: launcherLiteral });
  }

  const calls = descendantsOfKind(file, Node.isCallExpression);
  if (platform === 'darwin' && kind === 'core') {
    // This resolver is also exposed over IPC. Never join arbitrary module names
    // or redirect the unrelated file manager's writable data path
    if (!modulesDir) throw new Error('Darwin core requires the packaged modules directory');
    const packaged = readdirSync(modulesDir);
    const modules = ['discord_intents', 'discord_notifications', 'discord_webauthn'].filter(
      (name) => packaged.includes(name)
    );
    if (modules.length) {
      const lookup = one(
        calls.filter((call) => {
          if (!referenceName(call.expression)?.endsWith('.committedModulePaths.get')) return false;
          return firstAncestor(call, Node.isFunctionDeclaration)?.name?.text === 'getModulePath';
        }),
        'committed module lookup'
      );
      const name = one(lookup.arguments, 'module name');
      const result = firstAncestor(lookup, Node.isConditionalExpression);
      if (!Node.isIdentifier(name) || !result || result.whenFalse.kind !== SyntaxKind.NullKeyword)
        throw new Error(`${filename}: review changed module resolver fallback`);
      const allowed = modules
        .map((module) => `${name.text} === ${JSON.stringify(module)}`)
        .join(' || ');
      edits.push({
        node: result.whenFalse,
        value: `${allowed} ? require("node:path").join(__dirname, "..", "..", ${name.text}) : null`,
      });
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
      return (
        firstAncestor(call, Node.isFunctionDeclaration)?.name?.text === 'relaunchThroughLauncher'
      );
    }),
    'default app.relaunch call'
  );
  edits.push({
    node: relaunch,
    value: `(process.env.NIXCORD_RELAUNCH = "1", ${relaunch.expression.getText()}({ execPath: ${launcherLiteral}, args: process.argv.slice(1) }))`,
  });
  return edits;
}
