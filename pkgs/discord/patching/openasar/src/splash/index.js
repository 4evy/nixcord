const { app, ipcMain } = require('electron');
const { EventEmitter } = require('events');

let win;
exports.events = new EventEmitter();
exports.focusWindow = () => win?.focus();

exports.initSplash = (startMin, inactive) => {
  win = require('../utils/win')({
    show: false,
    width: 300,
    height: process.platform === 'darwin' ? 300 : 350
  }, 'splash');

  win.once('closed', () => {
    if (win) {
      win = null;
      app.quit();
    }
  });
  win.webContents.once('did-finish-load', () => win?.webContents.send('state', { status: 'starting' }));
  if (!startMin) win.once('ready-to-show', () => inactive ? win?.showInactive() : win?.show());
  if (process.env.OPENASAR_QUICKSTART || oaConfig.quickstart) setTimeout(exports.pageReady, 300);
};

// Desktop core, DOM readiness and quickstart can all signal the same launch
exports.pageReady = () => {
  if (!win) return;
  const splash = win;
  win = null;
  process.nextTick(() => exports.events.emit('APP_SHOULD_SHOW'));
  setTimeout(() => {
    if (!splash.isDestroyed()) splash.close();
  }, 100);
};

const fromSplash = event => event.sender === win?.webContents && event.senderFrame === event.sender.mainFrame;
ipcMain.on('sq', event => { if (fromSplash(event)) app.quit(); });
ipcMain.on('ss', event => { if (fromSplash(event)) exports.pageReady(); });
