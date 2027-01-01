// fallow-ignore-file unused-class-member
// Consumers use these snapshot views through inferred types across workspaces
import { type Type as NativeType, SymbolFlags, TypeFlags } from '@typescript/native/async';
import type { Node, Symbol, TypeChecker } from './ast.js';
import { resolveDeclarations } from './nodes.js';

// Type queries remain asynchronous; identity is scoped to one native snapshot
export class Type {
  constructor(
    readonly native: NativeType,
    readonly checker: TypeChecker
  ) {}
  private has(flags: TypeFlags): boolean {
    return Boolean(this.native.flags & flags);
  }
  isAny(): boolean {
    return this.has(TypeFlags.Any);
  }
  isUnknown(): boolean {
    return this.has(TypeFlags.Unknown);
  }
  isNull(): boolean {
    return this.has(TypeFlags.Null);
  }
  isUndefined(): boolean {
    return this.has(TypeFlags.Undefined);
  }
  isUnion(): boolean {
    return this.native.isUnionType();
  }
  isObject(): boolean {
    return this.native.isObjectType();
  }
  isBoolean(): boolean {
    return this.has(TypeFlags.Boolean);
  }
  isNumber(): boolean {
    return this.has(TypeFlags.Number);
  }
  isString(): boolean {
    return this.has(TypeFlags.String);
  }
  isNever(): boolean {
    return this.has(TypeFlags.Never);
  }
  getLiteralValue(): string | number | boolean | bigint | undefined {
    return this.native.isLiteralType() ? this.native.value : undefined;
  }
  async getUnionTypes(): Promise<Type[]> {
    if (!this.native.isUnionType()) return [];
    return (await this.native.getTypes()).map((t) => this.checker.wrapType(t));
  }
  async getNonNullableType(): Promise<Type> {
    return this.checker.wrapType(await this.native.getNonNullableType());
  }
  async getBaseTypeOfLiteralType(): Promise<Type> {
    return this.checker.wrapType(await this.checker.native.getBaseTypeOfLiteralType(this.native));
  }
  isArray(): Promise<boolean> {
    return this.checker.native.isArrayType(this.native);
  }
  isTuple(): Promise<boolean> {
    return this.checker.native.isTupleType(this.native);
  }
  async getNumberIndexType(): Promise<Type | undefined> {
    const element = await this.native.getNumberIndexType();
    return element && this.checker.wrapType(element);
  }
  async getStringIndexType(): Promise<Type | undefined> {
    const element = await this.native.getStringIndexType();
    return element && this.checker.wrapType(element);
  }
  async getArrayElementType(): Promise<Type | undefined> {
    if (this.native.isTupleType() || (await this.isArray())) return this.getNumberIndexType();
    return undefined;
  }
  getCallSignatures() {
    return this.native.getCallSignatures();
  }
  getConstructSignatures() {
    return this.native.getConstructSignatures();
  }
  async getProperties(): Promise<TypeSymbol[]> {
    return (await this.native.getProperties()).map((s) => new TypeSymbol(s, this.checker));
  }
  async getSymbol(): Promise<TypeSymbol | undefined> {
    const s = await this.native.getSymbol();
    return s && new TypeSymbol(s, this.checker);
  }
  async getAliasSymbol(): Promise<TypeSymbol | undefined> {
    const s = await this.native.getAliasSymbol();
    return s && new TypeSymbol(s, this.checker);
  }
}

class TypeSymbol {
  constructor(
    readonly native: Symbol['native'],
    readonly checker: TypeChecker
  ) {}
  getName(): string {
    return this.native.name;
  }
  isOptional(): boolean {
    return Boolean(this.native.flags & SymbolFlags.Optional);
  }
  resolveDeclarations(): Promise<Node[]> {
    return resolveDeclarations(this.native, (node) => this.checker.view.wrap(node));
  }
  async getTypeAtLocation(node: Node): Promise<Type> {
    return this.checker.wrapType(
      await this.checker.native.getTypeOfSymbolAtLocation(this.native, node.native)
    );
  }
}
