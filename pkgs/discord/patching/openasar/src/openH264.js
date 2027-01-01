const fs = require('fs');
const { join } = require('path');
const { app } = require('electron');

// Desktop core downloads this codec for the next launch
const pin = exports.pin = Object.freeze({
  version: '2.7.0',
  filename: 'libopenh264-2.7.0-linux64.8.so',
  url: 'https://ciscobinary.openh264.org/libopenh264-2.7.0-linux64.8.so.bz2',
  sha256: '1522f873a482923c5ec018a4415e1866898197528828c50f90fd300c94620df3'
});

exports.enable = () => {
  const file = join(require('./paths').getAssetCachePath(), 'openh264', pin.filename);
  try {
    if (!fs.lstatSync(file, { throwIfNoEntry: false })?.isFile()) return;
    const digest = require('crypto').createHash('sha256').update(fs.readFileSync(file)).digest('hex');
    if (digest !== pin.sha256) return;
    app.commandLine.appendSwitch('enable-libopenh264');
    app.commandLine.appendSwitch('openh264-library-path', file);
  } catch (error) {
    log('OpenH264', error);
  }
};
