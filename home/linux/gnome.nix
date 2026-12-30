{
  lib,
  pkgs,
  nixConfigDir,
  ...
}:

let
  # RDP adds its own monitor next to the headless one, and GNOME would keep the top bar and every window on
  # the headless one, where nobody sees them. This leaves only the RDP monitors on. When the client
  # disconnects, Mutter turns the headless monitor back on by itself.
  headlessMonitor = pkgs.writeShellApplication {
    name = "headless-monitor";
    runtimeInputs = [
      pkgs.glib
      pkgs.jq
      pkgs.mutter
      pkgs.systemd
    ];
    text = ''
      name=org.gnome.Mutter.DisplayConfig
      path=/org/gnome/Mutter/DisplayConfig

      # Mutter names virtual monitors in the order they appear, so the one GNOME Shell starts with is Meta-0.
      while read -r _; do
        state=$(busctl --user --json=short call "$name" "$path" "$name" GetCurrentState)
        mapfile -t rdp < <(jq -r '.data[1][][0][0] | select(. != "Meta-0")' <<< "$state")
        if [ "''${#rdp[@]}" -gt 0 ] && jq -e '[.data[2][][5][][0]] | index("Meta-0")' <<< "$state" > /dev/null; then
          args=(--logical-monitor --primary --monitor "''${rdp[0]}")
          for ((i = 1; i < ''${#rdp[@]}; i++)); do
            args+=(--logical-monitor --monitor "''${rdp[i]}" --right-of "''${rdp[i - 1]}")
          done
          # The client can disconnect before this runs.
          gdctl set "''${args[@]}" || true
        fi
      done < <(echo; exec gdbus monitor --session --dest "$name" --object-path "$path")
    '';
  };
in
{
  dconf.settings = {
    "org/gnome/desktop/background" = {
      picture-uri = "file://${nixConfigDir}/wallpapers/sky-grass.jpg";
      picture-uri-dark = "file://${nixConfigDir}/wallpapers/sky-grass.jpg";
    };
    # The desktop runs headless (nixos/desktop.nix), so only RDP reaches it and there is no screen to lock.
    # GNOME Shell cuts RDP and screen capture while its shield is up, and the idle blank raises the shield
    # even with locking off.
    "org/gnome/desktop/screensaver".lock-enabled = false;
    "org/gnome/desktop/session".idle-delay = lib.hm.gvariant.mkUint32 0;
  };

  xdg.configFile = {
    # gsd-power raises the shield when the lid closes while an app inhibits suspend, as Chrome does while it
    # plays audio. No setting controls this. An empty unit file masks the service for this user only, so GDM's
    # greeter keeps the copy that blanks the panel.
    "systemd/user/org.gnome.SettingsDaemon.Power.service".text = "";

    # Chrome waits at startup until a monitor exists, so without one the Agent Chrome would wait for RDP.
    "systemd/user/org.gnome.Shell@user.service.d/headless-monitor.conf".text = ''
      [Service]
      ExecStart=
      ExecStart=${lib.getExe' pkgs.gnome-shell "gnome-shell"} --mode=%i --virtual-monitor 1920x1080
    '';
  };

  systemd.user.services.headless-monitor = {
    Unit = {
      Description = "Turn off the headless monitor while RDP provides one";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = lib.getExe headlessMonitor;
      Restart = "always";
      RestartSec = 5;
    };
    Install.WantedBy = [ "gnome-session.target" ];
  };
}
