{
  lib,
  stdenv,
  autoPatchelfHook,
  addDriverRunpath,
  patchelf,
  python3,
  linkFarm,
  runtime,
  payload,
}:
let
  probeDir = linkFarm "phoenix-probe-libs" (
    lib.attrsets.mapAttrsToList (name: pkg: {
      inherit name;
      path = "${lib.attrsets.getLib pkg}/lib/${name}";
    }) runtime.probed
  );
  python = python3.withPackages (ps: [ ps.pyelftools ]);
in
stdenv.mkDerivation {
  pname = "discord-phoenix-unwrapped";
  inherit (payload) version meta;
  src = payload;
  strictDeps = true;
  dontUnpack = true;
  dontStrip = true;
  nativeBuildInputs = [
    autoPatchelfHook
    patchelf
  ];
  buildInputs = runtime.linked ++ runtime.dlopen ++ [ stdenv.cc.cc.lib ];
  autoPatchelfFlags = [ "--preserve-origin" ];
  # dlopen can originate in a shared library, not just the executable
  appendRunpaths = map (pkg: "${lib.attrsets.getLib pkg}/lib") runtime.dlopen ++ [
    "${addDriverRunpath.driverLink}/lib"
  ];
  preFixup = ''
    # Keep NSS out of LD_LIBRARY_PATH inherited by browsers and other children
    # Run after autoPatchelf so the host's dynamic string table is final
    patchLibraryProbe() {
      local host="$out/bin/discord-phoenix"
      for library in ${probeDir}/*; do
        test -f "$library" || { echo "Missing Phoenix library: $library" >&2; return 1; }
      done
      patchelf --add-rpath ${probeDir} "$host"
      ${python.interpreter} ${./patch-probe.py} "$host" ${probeDir}
    }
    postFixupHooks+=(patchLibraryProbe)
  '';
  installPhase = ''
    runHook preInstall
    cp -r "$src" "$out"
    chmod -R u+w "$out"
    # The helper clears its environment and dlopens the downloaded OpenH264
    # codec by fd, so it must load the codec's C++ runtime at startup
    helper="$out/lib/discord-phoenix/discord-openh264-helper"
    if [[ -x "$helper" ]]; then
      patchelf --add-needed libstdc++.so.6 "$helper"
    fi
    runHook postInstall
  '';
}
