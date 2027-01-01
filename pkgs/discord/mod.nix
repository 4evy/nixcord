{
  lib,
  clientMod,
  withVencord,
  vencord,
  withEquicord,
  equicord,
  withMoonlight,
  moonlight,
}:
assert lib.asserts.assertMsg (
  clientMod == null || !(withVencord || withEquicord || withMoonlight)
) "Discord: clientMod cannot be combined with a built-in mod";
assert lib.asserts.assertMsg (
  !(withVencord && withEquicord)
) "Discord: Vencord and Equicord cannot both be enabled";
assert lib.asserts.assertMsg (
  !withMoonlight || !(withVencord || withEquicord)
) "Discord: Moonlight cannot be combined with Vencord or Equicord";
assert lib.asserts.assertMsg (
  !withMoonlight || moonlight != null
) "Discord: withMoonlight requires a moonlight package";
assert lib.asserts.assertMsg (
  !withVencord || vencord != null
) "Discord: withVencord requires a vencord package";
assert lib.asserts.assertMsg (
  !withEquicord || equicord != null
) "Discord: withEquicord requires an equicord package";
if clientMod != null then
  clientMod
else if withVencord then
  {
    patcher = "${vencord}/${vencord.patcherPath or "patcher.js"}";
    dataDirEnv = "VENCORD_USER_DATA_DIR";
    dataDirSuffix = "/Library/Application Support/Vencord";
  }
else if withEquicord then
  {
    patcher = "${equicord}/${equicord.patcherPath or "desktop/patcher.js"}";
    dataDirEnv = "EQUICORD_USER_DATA_DIR";
    dataDirSuffix = "/Library/Application Support/Equicord";
  }
else if withMoonlight then
  {
    patcher = "${moonlight}/${moonlight.patcherPath or "injector.js"}";
    # Moonlight takes the original host explicitly. Nix owns updates
    invoke = ''.inject(require("node:path").join(__dirname, "../_app.asar"), { disablePersist: true })'';
  }
else
  null
