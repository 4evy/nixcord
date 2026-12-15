{
  lib,
  stdenv,
  autoPatchelfHook,
  addDriverRunpath,
  patchelf,
  runtime,
  payload,
}:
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
