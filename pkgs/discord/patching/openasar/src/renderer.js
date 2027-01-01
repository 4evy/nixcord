const { readFileSync } = require('fs');
const { join } = require('path');
const splash = require('./splash');

exports.isDiscord = contents =>
  /^https:\/\/(?:(?:canary|ptb|development)\.)?discord(?:app)?\.com\//.test(contents.getURL());

exports.attach = (_, window) => {
  const contents = window.webContents;
  let syncing = false;
  contents.on('dom-ready', () => {
    if (window.id !== global.mainWindowId || !exports.isDiscord(contents)) return;
    splash.pageReady();

    if (!syncing && oaConfig.themeSync !== false) {
      require('./theme').sync(contents, exports.isDiscord);
      syncing = true;
    }

    const script = readFileSync(join(__dirname, 'mainWindow.js'), 'utf8')
      .replace('<version>', oaVersion)
      .replace('<notrack>', oaConfig.noTrack !== false)
      .replace('<domopt>', oaConfig.domOptimizer !== false);

    // Electron clones the evaluation result across IPC, even if ignored
    const inject = code => contents.executeJavaScript(code + '\n;void 0;').catch(console.error);
    if (oaConfig.css) contents.insertCSS(oaConfig.css).catch(console.error);
    inject(script);
    if (oaConfig.js) inject(oaConfig.js);
  });
};
