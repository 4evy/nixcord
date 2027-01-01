import { quoteNixString } from '@nixcord/domain';

export function quoteAttrName(name: string): string {
  if (/^(assert|else|if|in|inherit|let|or|rec|then|with)$/.test(name)) return quoteNixString(name);
  return /^[A-Za-z_][A-Za-z0-9_'-]*$/.test(name) ? name : quoteNixString(name);
}
