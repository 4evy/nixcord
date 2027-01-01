{ pkgs }:
# Only the tray process needs GTK's Python bindings and GI search paths
pkgs.stdenvNoCC.mkDerivation {
  name = "sunbird-tray-python";
  dontUnpack = true;
  nativeBuildInputs = [
    pkgs.gobject-introspection
    pkgs.wrapGAppsHook3
  ];
  buildInputs = [
    pkgs.gtk3
    pkgs.libayatana-appindicator
  ];
  dontWrapGApps = true;
  installPhase = ''mkdir -p "$out/bin"'';
  # Python -I locates gi relative to argv[0], not a wrapped symlink
  preFixup = ''
    makeWrapper ${(pkgs.python3.withPackages (ps: [ ps.pygobject3 ])).interpreter} \
      "$out/bin/python3" "''${gappsWrapperArgs[@]}"
  '';
}
