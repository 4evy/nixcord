{
  openasar,
  extraPatches ? [ ],
}:
openasar.overrideAttrs (old: {
  passthru = builtins.removeAttrs (old.passthru or { }) [ "patched" ] // {
    unpatched = openasar;
  };
  patches =
    (old.patches or [ ])
    ++ [
      ./desktop-core.patch
      ./launcher.patch
      ./renderer.patch
    ]
    ++ extraPatches;
  # Nixpkgs first updates the codec filename and removes EnableDrDc
  postPatch = (old.postPatch or "") + ''
    patch -p1 --fuzz=0 < ${./chromium.patch}
    rm src/updater/moduleUpdater.js src/firstRun.js src/asarUpdate.js
  '';
})
