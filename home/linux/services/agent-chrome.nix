{
  config,
  lib,
  pkgs,
  ...
}:

let
  port = 9223;
  userDataDir = "${config.xdg.dataHome}/agent-chrome";

  args = [
    "--user-data-dir=${userDataDir}"
    "--remote-debugging-port=${toString port}"
    "--no-first-run"
    # Chrome would otherwise use the GNOME keyring, which prompts for a password when it is locked.
    "--password-store=basic"
    # A field trial turns this feature on. Chrome then draws only after a Wayland frame callback, and GNOME
    # sends none while the session is locked, so every screenshot times out.
    "--disable-features=WaylandExternalBeginFrameSource"
  ];
in
{
  programs.chrome-devtools.settings.browserUrl = "http://127.0.0.1:${toString port}";

  systemd.user.services.agent-chrome = {
    Unit = {
      Description = "Agent Chrome";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${lib.getExe pkgs.google-chrome} ${lib.escapeShellArgs args}";
      Restart = "always";
      RestartSec = 5;
    };
    Install.WantedBy = [ "gnome-session.target" ];
  };
}
