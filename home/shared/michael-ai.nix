{
  config,
  lib,
  pkgs,
  ...
}:

let
  home = config.home.homeDirectory;
  clone = lib.escapeShellArg "${home}/GitHub/michael-ai";
  git = lib.getExe pkgs.git;
  log = "${home}/Library/Logs/michael-ai-pull.log";

  pull = pkgs.writeShellScript "michael-ai-pull" ''
    set -eu

    [ -e ${clone}/.git ] || exit 0

    # A feature branch may be checked out. The job never merges into it.
    [ "$(${git} -C ${clone} symbolic-ref --short -q HEAD)" = master ] || exit 0

    # A conflicting dirty tree or a diverged master fails the pull and changes
    # nothing. The non-zero exit is intended, so the failure shows in the log.
    exec ${git} -C ${clone} pull --ff-only --quiet
  '';
in
{
  config = lib.mkMerge [
    (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      launchd.agents.michael-ai-pull = {
        enable = true;
        config = {
          ProgramArguments = [ "${pull}" ];
          StartInterval = 300;
          RunAtLoad = true;
          ProcessType = "Background";
          # git reads the gh credential helper from the global config under HOME.
          EnvironmentVariables.HOME = home;
          StandardOutPath = log;
          StandardErrorPath = log;
        };
      };
    })

    (lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      systemd.user.services.michael-ai-pull = {
        Unit.Description = "Fast-forward the michael-ai clone";
        Service = {
          Type = "oneshot";
          ExecStart = "${pull}";
        };
      };

      systemd.user.timers.michael-ai-pull = {
        Unit.Description = "Fast-forward the michael-ai clone every 5 minutes";
        Timer = {
          OnBootSec = "1min";
          OnUnitActiveSec = "5min";
        };
        Install.WantedBy = [ "timers.target" ];
      };
    })
  ];
}
