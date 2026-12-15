{
  lib,
  makeBinaryWrapper,
  wrapperArgs,
}:
finalAttrs:
let
  inherit (finalAttrs.passthru) unwrapped;
in
{
  passthru.unwrapped = finalAttrs.passthru.payload;

  strictDeps = true;
  nativeBuildInputs = [ makeBinaryWrapper ];
  dontUnpack = true;
  dontFixup = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications" "$out/bin"
    ln -s "${unwrapped}/Applications/Discord Phoenix.app" "$out/Applications/"
    mapfile -d "" -t args < ${unwrapped}/nix-support/wrapper-args
    makeBinaryWrapper "$(realpath ${lib.meta.getExe unwrapped})" "$out/bin/${finalAttrs.pname}" "''${args[@]}" \
      ${wrapperArgs}
    runHook postInstall
  '';
}
