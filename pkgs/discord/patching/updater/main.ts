// disableUpdater selects the local loader. Keep writable module data separate
// from the versioned directory that Nix stages before launch
import { bundle } from '../bundle.ts';
import { launcherEdits } from '../launcher/main.ts';

const [nativePath, platform, filename, launcher] = process.argv.slice(2);
if (
  !nativePath ||
  !['linux', 'darwin'].includes(platform) ||
  !filename ||
  (launcher !== undefined && launcher !== '--build-info' && !launcher.startsWith('/'))
) {
  throw new Error(
    'Usage: updater/main.ts <native-api.js> <linux|darwin> <extracted-file.js> [absolute-launcher|--build-info]'
  );
}
await using patch = await bundle(nativePath, filename);
const { file, Node, values, one, apply, descendantsOfKind } = patch;
const registration = one(
  values(file, 'exports.registerLocalModulePaths'),
  'local module registration export'
);
const properties = descendantsOfKind(registration, Node.isPropertyAccessExpression);
const resources = one(
  properties.filter((node) => node.name.text === 'getResources'),
  'local module resources lookup'
);
const register = one(
  properties
    .filter((node) => node.name.text === 'localModulesRoot')
    .map((node) => node.parent)
    .filter(Node.isCallExpression),
  'local module root registration'
);
one(values(file, 'exports.getUserDataVersioned'), 'versioned profile path export');
await apply([
  ...(launcher ? launcherEdits(patch, platform, 'host', launcher) : []),
  {
    node: registration,
    value: `function() {
      ${register.expression.getText()}(
        require("node:path").join(${resources.expression.getText()}.getUserDataVersioned(), "modules")
      );
      return true;
    }`,
  },
]);
console.log(launcher ? 'Patched stock module loader and launcher' : 'Patched stock module loader');
