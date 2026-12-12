import { readFileSync, writeFileSync } from 'node:fs';
import type { Expression } from 'typescript/ast';
import { bundle } from '../bundle.ts';

const [nativePath, mode, filename, runtimePath, buildInfo, modulesRoot] = process.argv.slice(2);
if (
  !nativePath ||
  !filename ||
  !['voice', 'index'].includes(mode ?? '') ||
  (mode === 'voice' && (!runtimePath || Boolean(buildInfo) !== Boolean(modulesRoot))) ||
  (mode === 'index' && runtimePath)
) {
  throw new Error(
    'Usage: krisp/main.ts <native-api.js> <voice|index> <index.js> ' +
      '[<runtime-path-js> [<build-info.json> <modules-root>]]'
  );
}
const metadata = buildInfo ? JSON.parse(readFileSync(buildInfo, 'utf8')) : undefined;
if (
  metadata !== undefined &&
  (!metadata || typeof metadata !== 'object' || Array.isArray(metadata))
) {
  throw new Error(`${buildInfo}: expected a build-info object`);
}
await using patch = await bundle(nativePath, filename, mode === 'voice' ? [runtimePath!] : []);
const {
  file,
  one,
  Node,
  nodeFactory: f,
  parsedExpressions,
  SyntaxKind,
  values,
  referenceName,
  apply,
  descendantsOfKind,
  parentOf,
  firstAncestor,
} = patch;
const member = (receiver: string | Expression, name: string) =>
  f.createPropertyAccessExpression(
    typeof receiver === 'string' ? f.createIdentifier(receiver) : receiver,
    undefined,
    f.createIdentifier(name),
    Node.NodeFlags.None
  );
const call = (expression: Expression, args: readonly Expression[]) =>
  f.createExpressionStatement(
    f.createCallExpression(expression, undefined, undefined, args, Node.NodeFlags.None)
  );
const assign = (left: Expression, right: Expression) =>
  f.createExpressionStatement(
    f.createBinaryExpression(
      undefined,
      left,
      undefined,
      f.createToken(SyntaxKind.EqualsToken),
      right
    )
  );
const string = (text: string) => f.createStringLiteral(text, Node.TokenFlags.None);
if (mode === 'voice') {
  const setKrispPath = () =>
    call(member('VoiceEngine', 'setKrispPath'), [f.createIdentifier('nixKrispPath')]);
  const setup = one(
    values(file, 'VoiceEngine.setupKrispPath').filter(
      (node) =>
        Node.isFunctionExpression(node) &&
        descendantsOfKind(node, SyntaxKind.CallExpression)
          .filter(Node.isCallExpression)
          .some(
            (call) =>
              referenceName(call.expression) === 'discordNative.nativeModules.getModulePath' &&
              call.arguments.some(
                (arg) => Node.isStringLiteral(arg) && arg.text === 'discord_krisp'
              )
          )
    ),
    'voice Krisp setup statement'
  );
  await apply([
    {
      node: parentOf(parentOf(setup, SyntaxKind.BinaryExpression), SyntaxKind.ExpressionStatement),
      value: [
        f.createVariableStatement(
          undefined,
          f.createVariableDeclarationList(
            [
              f.createVariableDeclaration(
                f.createIdentifier('nixKrispPath'),
                undefined,
                undefined,
                parsedExpressions[0]
              ),
            ],
            Node.NodeFlags.Const
          )
        ),
        f.createTryStatement(
          f.createBlock(
            [call(f.createIdentifier('require'), [f.createIdentifier('nixKrispPath')])],
            true
          ),
          f.createCatchClause(
            f.createVariableDeclaration(f.createIdentifier('e')),
            f.createBlock(
              [
                call(member('console', 'warn'), [
                  string('Failed to initialize Krisp via Node module before voice engine setup:'),
                  f.createIdentifier('e'),
                ]),
              ],
              true
            )
          )
        ),
        setKrispPath(),
        assign(
          member('VoiceEngine', 'setupKrispPath'),
          f.createFunctionExpression(
            undefined,
            undefined,
            undefined,
            undefined,
            [],
            undefined,
            f.createBlock([setKrispPath()], true)
          )
        ),
      ],
    },
  ]);
  if (metadata !== undefined) {
    metadata.localModulesRoot = modulesRoot;
    writeFileSync(buildInfo!, `${JSON.stringify(metadata, null, 2)}\n`);
  }
} else {
  const initialized = () => member(member('process', 'env'), 'NIXPKGS_KRISP_INITIALIZED');
  const initialize = one(
    descendantsOfKind(file, SyntaxKind.CallExpression)
      .filter(Node.isCallExpression)
      .filter(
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
  const guard = firstAncestor(statement, SyntaxKind.IfStatement);
  const condition = guard && Node.isIfStatement(guard) ? guard.expression : undefined;
  const guarded =
    condition &&
    Node.isBinaryExpression(condition) &&
    referenceName(condition.left) === 'process.env.NIXPKGS_KRISP_INITIALIZED' &&
    condition.operatorToken.kind === SyntaxKind.ExclamationEqualsEqualsToken &&
    Node.isStringLiteral(condition.right) &&
    condition.right.text === '1';
  if (!guarded) {
    await apply([
      {
        node: statement,
        value: f.createIfStatement(
          f.createBinaryExpression(
            undefined,
            initialized(),
            undefined,
            f.createToken(SyntaxKind.ExclamationEqualsEqualsToken),
            string('1')
          ),
          f.createBlock([statement, assign(initialized(), string('1'))], true)
        ),
      },
    ]);
  }
}
