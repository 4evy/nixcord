import * as ast from '@typescript/native/ast';
import type { Symbol as NativeSymbol } from '@typescript/native/async';
import type { Node, TypeChecker } from './ast.js';

export function forEachDescendant<T>(root: ast.Node, visit: (node: ast.Node) => T): T | undefined {
  const walk = (node: ast.Node): T | undefined => visit(node) ?? node.forEachChild(walk);
  return root.forEachChild(walk);
}

export async function resolveDeclarations(
  symbol: NativeSymbol,
  wrap: (declaration: ast.Declaration) => Node
): Promise<Node[]> {
  const declarations = await Promise.all(symbol.declarations.map((handle) => handle.resolve()));
  return declarations
    .values()
    .filter((node) => node !== undefined)
    .map(wrap)
    .toArray();
}

export const resolvedDeclaration = (node: Node, checker: TypeChecker): Node | undefined => {
  try {
    const shorthand = node.getParentIfKind(ast.SyntaxKind.ShorthandPropertyAssignment);
    const symbol =
      (shorthand && checker.getShorthandAssignmentValueSymbol(shorthand)) ??
      checker.getSymbolAtLocation(node) ??
      node.getSymbol();
    const resolved = symbol?.isAlias() ? symbol.getAliasedSymbol() : symbol;
    return resolved?.getValueDeclaration() ?? resolved?.getDeclarations()[0];
  } catch {
    return undefined;
  }
};

export const unwrapExpression = (node: Node): Node => {
  let native = node.native;
  // TypeScript 7.1 keeps skipOuterExpressions internal, so use public guards
  while (
    ast.isParenthesizedExpression(native) ||
    ast.isAssertionExpression(native) ||
    ast.isSatisfiesExpression(native) ||
    ast.isExpressionWithTypeArguments(native) ||
    ast.isNonNullExpression(native) ||
    ast.isPartiallyEmittedExpression(native)
  )
    native = native.expression;
  return node.view.wrap(native);
};
