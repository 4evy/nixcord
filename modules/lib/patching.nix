{ lib, ... }:
let
  inherit (import ./discord.nix { inherit lib; }) packageSupportsOverride;
  pluginAttrs = import ../../pkgs/build-client-mod/user-plugins.nix { inherit lib; };

  applyPostPatch =
    { cfg, pkg }:
    if packageSupportsOverride pkg "userPlugins" then
      pkg.override (old: {
        userPlugins = (old.userPlugins or { }) // cfg.userPlugins;
      })
    else
      # Keep packages that only expose overrideAttrs usable
      pkg.overrideAttrs (
        old:
        pluginAttrs cfg.userPlugins old
        // {
          postInstall = (old.postInstall or "") + ''
            cp package.json "$out"
          '';
        }
      );

  # Calling override on the configured package retains downstream overrideAttrs
  webVariant =
    pkg: buildWebExtension:
    pkg.override {
      inherit buildWebExtension;
      buildBrowser = !buildWebExtension;
    };

  mkWebExtension =
    pkg:
    if packageSupportsOverride pkg "buildBrowser" then
      webVariant pkg true
    else
      pkg.webExtension or (pkg.override { buildWebExtension = true; });

  mkBrowserBuild =
    { cfg, client }:
    let
      pkg = cfg.${client}.package;
      browserDir = pkg.browserDir or (if client == "equicord" then "dist/browser" else "dist");
    in
    if packageSupportsOverride pkg "buildBrowser" then
      applyPostPatch {
        inherit cfg;
        pkg = webVariant pkg false;
      }
    else
      (applyPostPatch { inherit cfg pkg; }).overrideAttrs (_old: {
        buildPhase = ''
          runHook preBuild
          flagsArray=()
          concatTo flagsArray buildFlags
          bun run --bun buildWeb --skip-extension "''${flagsArray[@]}"
          runHook postBuild
        '';
        installPhase = ''
          runHook preInstall
          mkdir --parents "$out"
          cp ${browserDir}/browser.js "$out/browser.js"
          cp ${browserDir}/browser.css "$out/browser.css"
          runHook postInstall
        '';
      });

in
{
  inherit applyPostPatch mkBrowserBuild mkWebExtension;
}
