import { bundle } from '../bundle.ts';

const [nativePath, mode, filename, extra] = process.argv.slice(2);
if (!nativePath || !filename || !['voice', 'index'].includes(mode) || extra !== undefined)
  throw new Error('Usage: krisp/main.ts <native-api.js> <voice|index> <index.js>');

await using patch = await bundle(nativePath, filename);
const {
  file,
  one,
  Node,
  SyntaxKind,
  values,
  referenceName,
  apply,
  rewrite,
  descendantsOfKind,
  firstAncestor,
} = patch;
if (mode === 'voice') {
  const setup = one(values(file, 'VoiceEngine.setupKrispPath'), 'voice Krisp setup');
  const statement = setup.parent.parent;
  if (!Node.isFunctionExpression(setup) || !Node.isExpressionStatement(statement))
    throw new Error(`${filename}: expected a Krisp setup assignment`);
  const calls = descendantsOfKind(setup, Node.isCallExpression);
  one(
    calls.filter((call) => referenceName(call.expression) === 'VoiceEngine.setKrispPath'),
    'voice Krisp path setter'
  );
  const lookup = one(
    calls.filter(
      (call) =>
        referenceName(call.expression) === 'discordNative.nativeModules.getModulePath' &&
        call.arguments.length === 1 &&
        Node.isStringLiteral(call.arguments[0]) &&
        call.arguments[0].text === 'discord_krisp'
    ),
    'voice Krisp module lookup'
  );
  // The staged CommonJS modules are siblings, regardless of profile or branch
  // Keep Discord's setup function and call it once after loading the module
  await apply([
    {
      node: statement,
      value: `{
        const nixKrispPath = require("node:path").join(__dirname, "..", "discord_krisp");
        try {
          require(nixKrispPath);
        } catch (e) {
          console.warn("Failed to initialize Krisp before voice engine setup:", e);
        }
        ${rewrite(statement, [{ node: lookup, value: 'nixKrispPath' }])}
        VoiceEngine.setupKrispPath();
      }`,
    },
  ]);
} else {
  const initialize = one(
    descendantsOfKind(file, Node.isCallExpression).filter(
      (node) =>
        referenceName(node.expression) === 'KrispModule._initialize' &&
        node.arguments.length === 1 &&
        Node.isIdentifier(node.arguments[0]) &&
        node.arguments[0].text === 'initializationParams'
    ),
    'Krisp module initialization call'
  );
  const statement = initialize.parent;
  if (!Node.isExpressionStatement(statement)) throw new Error('Expected initialization statement');
  // Preserve the guard when a module is post-processed again
  const condition = firstAncestor(statement, Node.isIfStatement)?.expression;
  const guarded =
    condition &&
    Node.isBinaryExpression(condition) &&
    referenceName(condition.left) === 'process.env.NIXPKGS_KRISP_INITIALIZED' &&
    condition.operatorToken.kind === SyntaxKind.ExclamationEqualsEqualsToken &&
    Node.isCallExpression(condition.right) &&
    referenceName(condition.right.expression) === 'String' &&
    condition.right.arguments.length === 1 &&
    referenceName(condition.right.arguments[0]) === 'process.pid';
  if (!guarded) {
    await apply([
      {
        node: statement,
        value: `if (process.env.NIXPKGS_KRISP_INITIALIZED !== String(process.pid)) {
          ${statement.getText()}
          process.env.NIXPKGS_KRISP_INITIALIZED = String(process.pid);
        }`,
      },
    ]);
  }
}
