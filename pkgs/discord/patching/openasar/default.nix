{
  openasar,
  extraPatches ? [ ],
}:
openasar.overrideAttrs (old: {
  passthru = builtins.removeAttrs (old.passthru or { }) [ "patched" ] // {
    unpatched = openasar;
  };
  # Install standalone modules and replacement splash and config handlers
  # before patching so extraPatches can target them too
  prePatch = (old.prePatch or "") + ''
    cp -R --no-preserve=mode ${./src}/. src/
  '';
  patches =
    (old.patches or [ ])
    ++ [
      ./module-paths.patch
      ./desktop-core.patch
      ./autostart.patch
      ./settings.patch
      ./windows.patch
      ./renderer.patch
    ]
    ++ extraPatches;
  # Nixpkgs patches moduleUpdater.js and updates the codec filename first
  postPatch = (old.postPatch or "") + ''
    patch -p1 --fuzz=0 < ${./chromium.patch}
    rm src/updater/{moduleUpdater,updater}.js src/firstRun.js src/asarUpdate.js
  '';
})
