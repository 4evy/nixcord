import { camelCase } from 'change-case';

const VALID_IDENTIFIER_START_PATTERN = /^[A-Za-z_]/;

function sanitizeIdentifierInput(name: string): string {
  return name
    .replace(/\s*\([^)]*\)\s*/g, '')
    .replace(/[^A-Za-z0-9'-]+/g, '_')
    .replace(/^_|_$/g, '');
}

function finalizeIdentifier(name: string, sanitized: string, converted: string): string {
  const needsPrefix =
    (name.startsWith('_') && !name.endsWith('_')) ||
    !VALID_IDENTIFIER_START_PATTERN.test(sanitized) ||
    !VALID_IDENTIFIER_START_PATTERN.test(converted);
  return needsPrefix ? `_${converted}` : converted;
}

/**
 * Reproduce older option names when generating compatibility migrations
 * Older releases preserved upstream acronym casing.
 */
export function toLegacyNixIdentifier(name: string): string {
  const sanitized = sanitizeIdentifierInput(name);
  const preserveAcronym = /[A-Z]{2}/.test(sanitized) && !sanitized.includes('_');
  return finalizeIdentifier(name, sanitized, preserveAcronym ? sanitized : camelCase(sanitized));
}

/**
 * Convert upstream names to Nix identifiers, keeping acronyms together:
 * ClearURLs becomes clearUrls, rather than clearUrLs.
 */
export function toNixIdentifier(name: string): string {
  const sanitized = sanitizeIdentifierInput(name.replaceAll('+', ' Plus '));
  const normalized = sanitized.replace(/([A-Z]{2,})s(?=$|[A-Z_'-])/g, '$1S');
  const converted = camelCase(normalized, { mergeAmbiguousCharacters: true });
  return finalizeIdentifier(name, sanitized, converted);
}
