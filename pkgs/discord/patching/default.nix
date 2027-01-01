{
  lib,
  stdenv,
  stdenvNoCC,
  callPackage,
  nix-update-script,
  writeShellApplication,
}:
let
  bun = callPackage ../../../nix/bun/bun.nix { };
  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./package.json
      ./bun.lock
    ];
  };
in
(callPackage ../../bun/build-package.nix { }) (
  finalAttrs:
  let
    tools = finalAttrs.finalPackage;
    mkPatcher =
      {
        name,
        script,
        extraArgs ? [ ],
      }:
      writeShellApplication {
        inherit name;
        # Keep ShellCheck and its GHC dependency graph out of Darwin package evaluation
        checkPhase = ''
          ${stdenvNoCC.shellDryRun} "$target"
        '';
        text = ''
          exec ${lib.meta.getExe bun} ${finalAttrs.passthru.scriptSource}/${script} \
            ${tools}/node_modules/typescript/dist/api/async/api.js${
              lib.strings.optionalString (extraArgs != [ ]) " ${lib.strings.escapeShellArgs extraArgs}"
            } "$@"
        '';
      };
  in
  {
    pname = "discord-patch-tools";
    version = "1.0.0";
    inherit src;
    bunDeps = (callPackage ../../bun/fetch-deps.nix { }) {
      name = "discord-patch-tools-bun-deps";
      inherit src;
      hash = "sha256-++y2qZv8A2A7c0Ot3oJxggn4iRmOVV/A+ik1Bnbt5xE=";
    };
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir --parents "$out"
      cp --recursive node_modules "$out/"
      runHook postInstall
    '';

    passthru = {
      # Keep source scripts independent of local node_modules installations
      scriptSource = lib.fileset.toSource {
        root = ./.;
        fileset = lib.fileset.unions [
          ./bundle.ts
          ./updater/main.ts
          ./launcher/main.ts
          ./krisp/main.ts
        ];
      };
      updater = mkPatcher {
        name = "patch-discord-updater";
        script = "updater/main.ts";
        extraArgs = [ stdenv.hostPlatform.parsed.kernel.name ];
      };
      launcher = mkPatcher {
        name = "patch-discord-launcher";
        script = "launcher/main.ts";
        extraArgs = [ stdenv.hostPlatform.parsed.kernel.name ];
      };
      krisp = lib.attrsets.genAttrs [ "voice" "index" ] (
        mode:
        mkPatcher {
          name = "patch-krisp-${mode}";
          script = "krisp/main.ts";
          extraArgs = [ mode ];
        }
      );
      updateScript = nix-update-script {
        attrPath = "discord-patch-tools";
        extraArgs = [
          "--flake"
          "--version=skip"
          "--no-src"
          "--custom-dep=bunDeps"
          "--override-filename=pkgs/discord/patching/default.nix"
        ];
      };
    };
  }
)
