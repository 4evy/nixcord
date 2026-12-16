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
const addGlobalPaths = properties.filter((node) => node.name.text === 'addGlobalPath');
if (addGlobalPaths.length !== 2 || addGlobalPaths[0].getText() !== addGlobalPaths[1].getText()) {
  throw new Error(`${filename}: review changed local module path registration`);
}
one(values(file, 'exports.getUserDataVersioned'), 'versioned profile path export');
await apply([
  {
    node: registration,
    value: `function() {
      ${addGlobalPaths[0].getText()}(
        require("path").join(${resources.expression.getText()}.getUserDataVersioned(), "modules")
      );
      return true;
    }`,
  },
]);
console.log('Patched stock module loader');
