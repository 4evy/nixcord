{
  lib,
  callPackage,
  pname,
  patches,
}:
callPackage ../bun/update-script.nix { } {
  inherit patches;
  attrPath = pname;
  extraArgs = [ "--version=branch=main" ];
  prepareLockfile = ''
    bun ${./prepare-package.ts}
  '';
  postUpdate = ''
    dependency=$(nix eval --raw ${lib.strings.escapeShellArg ".#${pname}.src.urls"} --apply builtins.head)
    bun ${./prepare-package.ts} "$source" package.json
    bun add --dev --lockfile-only --ignore-scripts "${pname}@$dependency"
    bun ${./normalize-lockfile.ts} ${lib.strings.escapeShellArg pname}
    bun install --lockfile-only --ignore-scripts --save-text-lockfile
  '';
}
