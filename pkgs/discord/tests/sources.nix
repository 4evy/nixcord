{ pkgs }:

pkgs.runCommand "discord-update-sources-check"
  {
    nativeBuildInputs = [
      pkgs.bash
      pkgs.jq
      pkgs.coreutils
    ];
  }
  ''
    bash ${./sources.sh} \
      ${../sources/update/main.sh}
    touch "$out"
  ''
