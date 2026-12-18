{ pkgs }:

let
  inherit (pkgs) lib;
  patchTools = pkgs.callPackage ../patching { };
  vencord = pkgs.writeTextDir "patcher.js" ''
    require('node:fs').writeFileSync(process.env.MOD_MARKER, __filename);
  '';
  equicord = pkgs.writeTextDir "desktop/patcher.js" ''
    require('node:fs').writeFileSync(process.env.MOD_MARKER, __filename);
  '';
  krispModule = pkgs.writeTextDir "index.js" ''
    require('node:fs').writeFileSync(process.env.KRISP_MARKER, __filename);
  '';
  runCase =
    {
      name,
      withOpenASAR ? false,
      mod ? null,
      hasKrispModule ? false,
    }:
    let
      resourcesDir = "$out/${name}/Discord App/resources";
      modulesDir = "$out/${name}/Discord App/modules";
      hostName = if mod == null then "app.asar" else "_app.asar";
      installer = import ../install.nix {
        inherit
          lib
          resourcesDir
          modulesDir
          withOpenASAR
          mod
          hasKrispModule
          krispModule
          ;
        patchStockUpdater = patchTools.updater;
        patchVoiceKrisp = patchTools.krisp.voice;
        inherit (pkgs) python3 asar;
        openasar = "./openasar.asar";
        krispRuntimePath = "require('path').join(process.env.TEST_MODULES, 'discord_krisp')";
      };
    in
    ''
      resources="${resourcesDir}"
      modules="${modulesDir}"
      mkdir --parents "$resources" "$modules/discord_voice" "$modules/discord_krisp"
      cp stock.asar "$resources/app.asar"
      cp build_info.json "$resources/build_info.json"
      cp voice.js "$modules/discord_voice/index.js"
      printf 'obsolete module\n' > "$modules/discord_krisp/obsolete"

      ${installer}

      bun check-build-info.cjs "$resources/build_info.json"
      asar extract "$resources/${hostName}" "${name}-host"
      ${
        if withOpenASAR then
          ''
            cmp openasar.asar "$resources/${hostName}"
            bun "${name}-host/bundle.js"
          ''
        else
          ''
            cmp host/preserved.txt "${name}-host/preserved.txt"
            bun check-loader.cjs "$PWD/${name}-host/bundle.js"
          ''
      }
      ${
        if mod == null then
          ''
            test -f "$resources/app.asar"
            test ! -e "$resources/_app.asar"
          ''
        else
          ''
            export MOD_MARKER="$PWD/${name}-mod-marker"
            bun "$resources/app.asar"
            bun - "$MOD_MARKER" ${lib.strings.escapeShellArg mod.patcher} <<'JS'
            const assert = require('node:assert/strict');
            const fs = require('node:fs');
            assert.equal(fs.readFileSync(process.argv[2], 'utf8'), process.argv[3]);
            JS
          ''
      }
      ${
        if hasKrispModule then
          ''
            test ! -e "$modules/discord_krisp/obsolete"
            test ! -L "$modules/discord_krisp"
            test -w "$modules/discord_krisp/index.js"
            cmp ${krispModule}/index.js "$modules/discord_krisp/index.js"
            export TEST_MODULES="$modules"
            export KRISP_MARKER="$PWD/${name}-krisp-marker"
            bun check-voice.cjs "$modules/discord_voice/index.js"
          ''
        else
          ''
            cmp voice.js "$modules/discord_voice/index.js"
            test -f "$modules/discord_krisp/obsolete"
          ''
      }
    '';
in
pkgs.runCommand "discord-install-test"
  {
    nativeBuildInputs = [
      pkgs.asar
      (pkgs.callPackage ../../../nix/bun/bun.nix { })
    ];
  }
  ''
    set -o errexit -o nounset -o pipefail

    mkdir host openasar-host
    cat > host/bundle.js <<'JS'
    const path = require('node:path');
    const paths = {
      getResources: () => '/resources',
      getUserDataVersioned: () => '/user data/discordcanary/0.0.123'
    };
    exports.getUserDataVersioned = paths.getUserDataVersioned;
    exports.registered = [];
    const globalPaths = { addGlobalPath: dir => exports.registered.push(dir) };
    exports.registerLocalModulePaths = function (buildInfo) {
      if (buildInfo.localModulesRoot != null) {
        globalPaths.addGlobalPath(buildInfo.localModulesRoot);
        return true;
      }
      if (!buildInfo.standaloneModules) return false;
      globalPaths.addGlobalPath(path.join(paths.getResources(), 'standalone_modules'));
      return true;
    };
    JS
    printf 'unrelated host payload\n' > host/preserved.txt
    printf 'module.exports = "OpenASAR fixture";\n' > openasar-host/bundle.js
    asar pack host stock.asar
    asar pack openasar-host openasar.asar

    cat > build_info.json <<'JSON'
    {"releaseChannel":"canary","version":"0.0.123","disableUpdater":false,"custom":{"enabled":true,"values":[1,"two",null]}}
    JSON
    cat > check-build-info.cjs <<'JS'
    const assert = require('node:assert/strict');
    const fs = require('node:fs');
    const original = JSON.parse(fs.readFileSync('build_info.json', 'utf8'));
    const installed = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
    assert.deepEqual(installed, { ...original, disableUpdater: true });
    JS

    cat > check-loader.cjs <<'JS'
    const assert = require('node:assert/strict');
    const loader = require(process.argv[2]);
    assert.equal(loader.registerLocalModulePaths({ disableUpdater: true }), true);
    assert.deepEqual(loader.registered, ['/user data/discordcanary/0.0.123/modules']);
    JS

    # Linux autostart already honors the wrapper for Exec, but not for Name
    cat > linux-host.js <<'JS'
    const assert = require('node:assert/strict');
    const path = require('node:path');
    const host = {
      1() {
        const name = path.basename(process.execPath, '.exe');
        const launcher = process.env.DISCORD_LAUNCHER_PATH;
        return {name, exec: launcher ?? process.execPath};
      }
    };
    const app = {
      commandLine: {
        getSwitchValue: () => 'UserFeature',
        appendSwitch(key, value) { assert.equal(value, 'UserFeature,StockFeature'); }
      }
    };
    app.commandLine.appendSwitch('enable-features', 'StockFeature');
    const disabled = ['StockFeature'];
    app.commandLine.appendSwitch('disable-features', disabled.join(','));
    function relaunchThroughLauncher() { app.relaunch(); }
    assert.deepEqual(host[1](), {name: 'DiscordPTB', exec: '/opt/DiscordPTB'});
    JS
    bun ${patchTools.scriptSource}/launcher/main.ts \
      ${patchTools}/node_modules/typescript/dist/api/async/api.js linux host linux-host.js /opt/DiscordPTB
    DISCORD_LAUNCHER_PATH=/opt/DiscordPTB bun linux-host.js

    # Exercise Darwin's updater-free fallbacks from inside the core archive
    mkdir -p modules/{discord_desktop_core/core.asar,discord_intents,discord_notifications,discord_voice}
    core=modules/discord_desktop_core/core.asar/bundle.js
    cat > original-core.js <<'JS'
    const path = require('node:path');
    const assert = require('node:assert/strict');
    let injectedUpdater;
    function getModulePath(name) {
      const updater = injectedUpdater?.getUpdater();
      return updater != null ? updater.committedModulePaths.get(name) ?? null : null;
    }
    for (const name of ['discord_intents', 'discord_notifications']) {
      assert.equal(getModulePath(name), path.resolve('modules', name));
    }
    assert.equal(getModulePath('discord_webauthn'),
      process.argv[2] === 'full' ? path.resolve('modules/discord_webauthn') : null);
    // Unrelated and caller-controlled paths must not be resolved
    for (const name of ['discord_voice', '../discord_intents', '__proto__']) {
      assert.equal(getModulePath(name), null);
    }
    injectedUpdater = { getUpdater: () => ({
      committedModulePaths: new Map([['discord_intents', '/override']])
    }) };
    assert.equal(getModulePath('discord_intents'), '/override');
    assert.equal(getModulePath('discord_notifications'), null);

    let requested;
    const app = {
      relaunch(options) {
        requested = {options, marker: process.env.NIXCORD_RELAUNCH};
      }
    };
    function relaunchThroughLauncher() { app.relaunch(); }
    relaunchThroughLauncher();
    assert.deepEqual(requested, {
      options: {execPath: '/launcher', args: [__filename, process.argv[2], '--switch', 'two words']},
      marker: '1'
    });
    JS
    for variant in minimal full; do
      if [[ "$variant" = full ]]; then mkdir modules/discord_webauthn; fi
      cp original-core.js "$core"
      bun ${patchTools.scriptSource}/launcher/main.ts \
        ${patchTools}/node_modules/typescript/dist/api/async/api.js darwin core "$core" /launcher modules
      bun "$core" "$variant" --switch 'two words'
    done

    cat > voice.js <<'JS'
    const VoiceEngine = {
      paths: [],
      setKrispPath(path) { this.paths.push(path); }
    };
    const discordNative = {
      nativeModules: {
        getModulePath() { throw new Error('unmanaged Krisp lookup attempted'); }
      }
    };
    VoiceEngine.setupKrispPath = function () {
        const krispPath = discordNative?.nativeModules?.getModulePath('discord_krisp');
        if (krispPath != null) {
            VoiceEngine.setKrispPath(krispPath);
        }
    };
    module.exports = VoiceEngine;
    JS
    cat > check-voice.cjs <<'JS'
    const assert = require('node:assert/strict');
    const fs = require('node:fs');
    const path = require('node:path');
    const voice = require(process.argv[2]);
    const krispPath = path.join(process.env.TEST_MODULES, 'discord_krisp');
    assert.deepEqual(voice.paths, [krispPath]);
    voice.setupKrispPath();
    assert.deepEqual(voice.paths, [krispPath, krispPath]);
    assert.equal(
      fs.readFileSync(process.env.KRISP_MARKER, 'utf8'),
      path.join(krispPath, 'index.js')
    );
    JS

    ${runCase { name = "stock"; }}
    ${runCase {
      name = "openasar";
      withOpenASAR = true;
    }}
    ${runCase {
      name = "vencord-stock";
      mod = {
        patcher = "${vencord}/patcher.js";
        dataDirEnv = "VENCORD_USER_DATA_DIR";
        dataDirSuffix = "/Library/Application Support/Vencord";
      };
      hasKrispModule = true;
    }}
    ${runCase {
      name = "equicord-openasar";
      withOpenASAR = true;
      mod = {
        patcher = "${equicord}/desktop/patcher.js";
        dataDirEnv = "EQUICORD_USER_DATA_DIR";
        dataDirSuffix = "/Library/Application Support/Equicord";
      };
      hasKrispModule = true;
    }}
  ''
