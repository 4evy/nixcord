const { app, BrowserWindow, ipcMain, shell } = require('electron');
const { isDiscord } = require('../renderer');
const { launcherPath } = require('../utils/buildInfo');

let win;
exports.open = () => {
  if (win) return win.show();
  win = require('../utils/win')({ width: 500, height: 650 }, 'config');
  win.once('closed', () => { win = null; });

  const config = settings.get('openasar', {});
  if (!config.setup) {
    settings.set('openasar', { ...config, setup: true });
    settings.save();
  }
};

ipcMain.on('DISCORD_UPDATED_QUOTES', (event, command) => {
  if (command !== 'o' || event.senderFrame !== event.sender.mainFrame) return;
  if (BrowserWindow.fromWebContents(event.sender)?.id === global.mainWindowId && isDiscord(event.sender)) {
    exports.open();
  }
});

// The hosted editor owns only its controls, never local JS or Chromium flags
const editable = config => {
  const result = {};
  for (const key of ['noTrack', 'noTyping', 'themeSync', 'quickstart', 'multiInstance']) {
    if (typeof config[key] === 'boolean') result[key] = config[key];
  }
  if (['perf', 'battery', 'balanced'].includes(config.cmdPreset)) result.cmdPreset = config.cmdPreset;
  if (typeof config.css === 'string') result.css = config.css;
  return result;
};

const fromConfig = event => event.sender === win?.webContents && event.senderFrame === event.sender.mainFrame;

ipcMain.on('cg', event => {
  event.returnValue = fromConfig(event) ? editable(settings.get('openasar')) : null;
});

ipcMain.on('cs', (event, value) => {
  // String requests switch release channels, which Nix manages
  if (!fromConfig(event) || !value || typeof value !== 'object') return;
  settings.set('openasar', { ...settings.get('openasar'), ...editable(value) });
  settings.save();
});

ipcMain.on('cr', event => {
  if (!fromConfig(event)) return;
  settings.save();
  process.env.NIXCORD_RELAUNCH = '1';
  app.relaunch({ execPath: launcherPath || app.getPath('exe'), args: process.argv.slice(1) });
  app.exit(0);
});

ipcMain.on('of', event => {
  if (fromConfig(event)) shell.openPath(settings.path);
});
