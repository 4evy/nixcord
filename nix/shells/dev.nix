{ pkgs }:
pkgs.mkShellNoCC {
  packages = with pkgs; [
    actionlint
    deadnix
    git
    jq
    nix-update
    nixfmt
    (callPackage ../bun/bun.nix { })
    npins
    shellcheck
    statix
    treefmt
    yamllint
    zizmor
  ];

  shellHook = ''
    echo "Development shell"
    echo "Run 'bun install --frozen-lockfile' once, then 'bun run check' and 'nix flake check'."
    echo "Run './nix/benchmark-eval.sh [GIT_REF]' to compare evaluator cost and check IFD."
  '';
}
