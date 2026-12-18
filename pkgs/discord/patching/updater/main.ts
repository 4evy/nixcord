// disableUpdater selects the local loader. Keep writable module data separate
// from the versioned directory that Nix stages before launch
import { bundle } from '../bundle.ts';

const [nativePath, filename] = process.argv.slice(2);
if (!nativePath || !filename) {
  throw new Error('Usage: updater/main.ts <native-api.js> <extracted-file.js>');
}
await using patch = await bundle(nativePath, filename);
const { file, Node, SyntaxKind, values, one, apply, descendantsOfKind } = patch;
const registration = one(
  values(file, 'exports.registerLocalModulePaths'),
  'local module registration export'
);
const properties = descendantsOfKind(registration, SyntaxKind.PropertyAccessExpression).filter(
  Node.isPropertyAccessExpression
);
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
console.log('Patched stock module loader');
