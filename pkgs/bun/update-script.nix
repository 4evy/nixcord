{
  lib,
  pkgs,
  writeShellApplication,
  nix-update-script,
  nix,
  callPackage,
  patch,
  coreutils,
}:
{
  attrPath,
  patches,
  extraArgs ? [ ],
  prepareLockfile ? "",
  postUpdate ? "",
}:
let
  update =
    args:
    lib.strings.escapeShellArgs (nix-update-script {
      inherit attrPath;
      extraArgs = [
        "--flake"
        "--override-filename=pkgs/${attrPath}/default.nix"
      ]
      ++ args;
    });
in
lib.meta.getExe (writeShellApplication {
  name = "update-${attrPath}";
  runtimeInputs = [
    coreutils
    nix
    (callPackage ../../nix/bun/bun.nix { })
    patch
  ];
  # nix-update 1.16 resolves <nixpkgs> when running flake update hooks
  runtimeEnv.NIX_PATH = "nixpkgs=${pkgs.path}";
  text = ''
    ${update ([ "--src-only" ] ++ extraArgs)}

    # Bun lockfile generation is not supported by nix-update yet
    root="$PWD"
    source=$(nix build --no-link --print-out-paths .#${attrPath}.src)
    work=$(mktemp --directory)
    trap 'rm --recursive --force -- "$work"' EXIT
    cp --recursive "$source/." "$work/"
    chmod --recursive u+w "$work"
    cd -P "$work"
    # Embed store dependencies instead of reading paths from the lazy flake source
    ${lib.strings.concatMapStringsSep "\n" (
      file: "patch --strip=1 < ${lib.strings.escapeShellArg "${file}"}"
    ) patches}
    cp "$root/pkgs/${attrPath}/bun.lock" bun.lock
    ${prepareLockfile}
    bun install --lockfile-only --ignore-scripts
    cp bun.lock "$root/pkgs/${attrPath}/bun.lock"
    cd "$root"

    ${update [
      "--version=skip"
      "--no-src"
      "--custom-dep=bunDeps"
    ]}
    ${postUpdate}
  '';
})
