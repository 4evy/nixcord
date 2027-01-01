const fs = require('fs');
const file = require('path').join(require('./paths').getUserData(), 'openasarSplash.css');

// Runs in the main window. Only copy colors, never Discord's userDataCache
const readColors = () => {
  const style = getComputedStyle(document.body);
  const color = key => style.getPropertyValue(key).trim();
  const tokens = {
    '--background-primary': '--background-base-low',
    '--background-secondary': '--background-base-lower',
    '--brand-experiment': '--brand-500',
    '--header-primary': '--text-strong',
    '--text-muted': '--text-muted'
  };
  const rules = [];
  for (const [key, token] of Object.entries(tokens)) {
    const value = color(token) || color(key);
    if (CSS.supports('color', value)) rules.push(key + ':' + value + ';');
  }
  return rules.length ? 'body {' + rules.join('') + '}' : '';
};

let css;
try {
  css = fs.readFileSync(file, 'utf8');
} catch (error) {
  if (error.code !== 'ENOENT') log('Theme', error);
}

exports.apply = contents => {
  if (css) contents.insertCSS(css).catch(console.error);
};

exports.sync = (contents, isDiscord) => {
  const script = '(' + readColors.toString() + ')()';
  const update = async () => {
    if (contents.isLoadingMainFrame() || !isDiscord(contents)) return;
    const next = await contents.executeJavaScriptInIsolatedWorld(1, [{ code: script }]);
    if (!next || next === css || contents.isDestroyed() || !isDiscord(contents)) return;
    fs.writeFileSync(file, next);
    css = next;
  };
  const timer = setInterval(() => update().catch(console.error), 10000);
  contents.once('destroyed', () => clearInterval(timer));
};
