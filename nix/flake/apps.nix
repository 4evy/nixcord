{ pkgs, packages }:
let
  inherit (pkgs) lib;
  gitPluginPackages = [
    "equicord"
    "vencord"
  ];
  mkApp = description: package: {
    type = "app";
    program = lib.meta.getExe package;
    meta = { inherit description; };
  };
  updatable = lib.attrsets.filterAttrs (_: package: package ? updateScript) (
    builtins.removeAttrs packages [ "openasar" ]
  );
  # Update generator inputs before refreshing the generator's own lockfile hash
  updatePackages = lib.trivial.pipe updatable [
    builtins.attrNames
    (lib.lists.remove "generate")
    (names: names ++ lib.lists.optional (updatable ? generate) "generate")
  ];
  runUpdate =
    script:
    if builtins.isList script then
      lib.strings.escapeShellArgs script
    else
      lib.strings.escapeShellArg script;
  update = pkgs.writeShellApplication {
    name = "update";
    # nix-update 1.16 resolves <nixpkgs> when running flake update hooks
    runtimeEnv.NIX_PATH = "nixpkgs=${pkgs.path}";
    text = ''
      if [[ $# -eq 0 ]]; then
        set -- ${lib.strings.escapeShellArgs updatePackages}
      fi
      # Shortcuts prepend package names, so help can follow a target
      for package in "$@"; do
        case "$package" in
          -h|--help)
            echo 'Usage: nix run .#update -- [PACKAGE ...]'
            echo 'With no arguments, update all local package pins and dependency hashes'
            echo 'Targets: ${lib.strings.concatStringsSep " " updatePackages}'
            echo 'OpenASAR follows the nixpkgs-packages flake input'
            exit 0
            ;;
          ${lib.strings.concatStringsSep "|" updatePackages}) ;;
          *) echo "Unknown update target: $package" >&2; exit 1 ;;
        esac
      done
      for package in "$@"; do
        case "$package" in
          ${lib.strings.concatMapStringsSep "\n" (name: ''
            ${lib.strings.escapeShellArg name})
              ${runUpdate updatable.${name}.updateScript}
              ;;
          '') updatePackages}
        esac
      done
    '';
  };
  updateApp =
    description: names:
    mkApp description (
      pkgs.writeShellApplication {
        name = "update-${lib.strings.concatStringsSep "-" names}";
        text = ''
          exec ${lib.meta.getExe update} ${lib.strings.escapeShellArgs names} "$@"
        '';
      }
    );
in
{
  update = mkApp "Update all local package pins, or selected package names, with nix-update" update;
  update-plugins = updateApp "Update Vencord, Equicord and Moonlight plugins" (
    gitPluginPackages ++ [ "moonlight" ]
  );
  update-discord = updateApp "Update Discord packages available on this system" (
    builtins.filter (
      name: lib.strings.hasPrefix "discord" name && name != "discord-phoenix-patched"
    ) updatePackages
  );

  generate = mkApp "Regenerate plugin option files" (
    pkgs.writeShellApplication {
      name = "generate-plugin-options";
      runtimeInputs = [
        pkgs.coreutils
        pkgs.git
        pkgs.nix
        pkgs.nixfmt
      ];
      text = ''
        if [[ "''${GENERATE_WITH_GIT:-0}" == "1" ]]; then
          generate_tmp=$(mktemp --directory)
          cleanup() {
            rm --recursive --force -- "$generate_tmp"
          }
          trap cleanup EXIT

          ${lib.strings.concatMapStringsSep "\n" (
            name:
            let
              inherit (packages.${name}) src;
            in
            ''
              git init --quiet "$generate_tmp/${name}"
              git -C "$generate_tmp/${name}" remote add origin ${lib.strings.escapeShellArg "https://github.com/${src.owner}/${src.repo}"}
              git -C "$generate_tmp/${name}" fetch --no-tags --shallow-since="60 days ago" origin ${lib.strings.escapeShellArg src.rev}
              git -C "$generate_tmp/${name}" checkout --detach FETCH_HEAD
            ''
          ) gitPluginPackages}

          generated=$(nix build --impure --no-link --print-out-paths \
            --file ${../generate-with-git.nix} \
            --argstr root "$PWD" \
            --argstr system ${lib.strings.escapeShellArg pkgs.stdenv.hostPlatform.system} \
            --argstr vencordSource "$generate_tmp/vencord" \
            --argstr equicordSource "$generate_tmp/equicord")
        else
          generated=$(nix build .#generate --no-link --print-out-paths)
        fi

        mkdir --parents ./modules/plugins
        cp --recursive "$generated/plugins/." ./modules/plugins/
        chmod --recursive u+w ./modules/plugins
        nixfmt ./modules/plugins/*.nix ./modules/plugins/{options,schema}/*.nix
      '';
    }
  );

  update-goofcord = updateApp "Refresh GoofCord's Bun dependency cache" [ "goofcord" ];
}
