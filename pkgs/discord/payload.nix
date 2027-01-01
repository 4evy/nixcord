{
  lib,
  stdenvNoCC,
  brotli,
  callPackage,
  pname,
  version,
  src,
  meta,
  layout,
  moduleSrcs,
  patchTools,
  krispModule,
  withOpenASAR,
}:
let
  inherit (stdenvNoCC.hostPlatform) isDarwin;
  hostDir = if isDarwin then builtins.dirOf layout.appDir else layout.appDir;
  modules = builtins.removeAttrs moduleSrcs [ "discord_krisp" ];
in
stdenvNoCC.mkDerivation {
  pname = "${pname}-payload";
  inherit version src;
  meta = builtins.removeAttrs meta [ "mainProgram" ];
  nativeBuildInputs = [ brotli ];
  dontUnpack = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    # Both host and module archives have a single files/ prefix
    extractDistro() {
      mkdir --parents "$2"
      brotli --decompress < "$1" | tar --extract --file=- --strip-components=1 --directory="$2"
    }

    extractDistro "$src" "$out/${hostDir}"
    ${lib.strings.concatMapAttrsStringSep "\n" (name: archive: ''
      extractDistro ${archive} "$out/${layout.modulesDir}/${name}"
    '') modules}

    ${lib.strings.optionalString isDarwin ''
      # The host archive includes a separate launcher bundle with mode-000 links
      find "$out/${hostDir}" -type l -exec chmod --no-dereference 777 {} +
    ''}

    runHook postInstall
  '';

  postInstall = callPackage ./prepare.nix {
    inherit withOpenASAR krispModule;
    hasKrispModule = moduleSrcs ? discord_krisp;
    patchStockUpdater = patchTools.updater;
    patchLauncher = patchTools.launcher;
    patchVoiceKrisp = patchTools.krisp.voice;
    resourcesDir = "$out/${layout.resourcesDir}";
    modulesDir = "$out/${layout.modulesDir}";
  };
}
