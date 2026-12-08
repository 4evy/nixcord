{
  lib,
  testers,
  package,
}:
testers.runNixOSTest {
  name = "discord-phoenix-launch";
  nodes.machine =
    { pkgs, ... }:
    let
      swayConfig = pkgs.writeText "phoenix-test-sway.conf" ''
        xwayland disable
        exec ${lib.getExe' pkgs.gtk3 "gtk-launch"} com.discord.libdiscord
      '';
    in
    {
      users.users.alice = {
        isNormalUser = true;
        uid = 1000;
      };
      services.getty.autologinUser = "alice";
      programs.sway.enable = true;
      hardware.graphics.enable = true;
      virtualisation.memorySize = 2048;
      environment.systemPackages = [
        package
        pkgs.jq
      ];
      programs.bash.loginShellInit = ''
        if [[ $(tty) == /dev/tty1 ]]; then
          export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1
          export SWAYSOCK="$XDG_RUNTIME_DIR/phoenix-test.sock"
          exec sway --config ${swayConfig}
        fi
      '';
    };

  testScript =
    { nodes, ... }:
    let
      uid = toString nodes.machine.users.users.alice.uid;
    in
    ''
      machine.wait_until_succeeds(
          "swaymsg -s /run/user/${uid}/phoenix-test.sock -t get_tree "
          "| jq -e 'any(.. | objects; .visible and .app_id == \"com.discord.libdiscord\")'",
          timeout=120,
      )
    '';
}
