{
  lib,
  stdenvNoCC,
  nodejs,
  pnpm_10,
  pnpmConfigHook,
  src,
  version,
  pnpmDeps,
}:
# Capture the definitions evaluated by the bundler, including dynamic settings
# and choices. Generating options should not require compiling the Rust loader
stdenvNoCC.mkDerivation {
  pname = "equicord-phoenix-plugins";
  inherit src version pnpmDeps;
  strictDeps = true;
  pnpmRoot = "plugins";
  nativeBuildInputs = [
    nodejs
    pnpm_10
    pnpmConfigHook
  ];
  postPatch = ''
    substituteInPlace plugins/bundle.ts \
      --replace-fail 'const bundles = await' 'const catalog = [];
    const bundles = await' \
      --replace-fail 'const plugin = metadata(dir, code);' 'const plugin = metadata(dir, code);
        const { name, description, required, enabledByDefault, settings } = plugin;
        // Keep the shape but not volatile data such as TextReplace rule IDs
        const definitions = Object.fromEntries(Object.entries(settings?.def ?? {}).map(([key, def]) => {
            // Phoenix supplies soundpack IDs at runtime, outside the build sandbox
            if (name === "CustomSounds" && key === "soundpack" && Object.getOwnPropertyDescriptor(def, "options")?.get) {
                return [key, { type: "string", description: def.description, default: "" }];
            }
            if (def.type === "custom" && def.default && typeof def.default === "object") {
                return [key, { ...def, type: Array.isArray(def.default) ? "list" : "object", default: undefined }];
            }
            return [key, def];
        }));
        catalog.push({ name, description, required, enabledByDefault, settings: definitions });' \
      --replace-fail 'await bundleQuickCss(root);' 'await bundleQuickCss(root);
    catalog.sort((a, b) => a.name < b.name ? -1 : a.name > b.name ? 1 : 0);
    await writeFile(join(out, "../catalog.json"), JSON.stringify(catalog,
        (_, value) => typeof value === "bigint" ? String(value) : value));'
  '';
  buildPhase = ''
    runHook preBuild
    pnpm --dir plugins run bundle
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    test -f dist/catalog.json
    mv dist "$out"
    runHook postInstall
  '';
  meta = {
    description = "Equicord Phoenix bundled plugins and option catalog";
    homepage = "https://github.com/Equicord/Equicord-2";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
  };
}
