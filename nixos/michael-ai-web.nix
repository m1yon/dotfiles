{
  config,
  lib,
  pkgs,
  username,
  homeDirectory,
  ...
}:

let
  port = 3780;
  clone = "${homeDirectory}/GitHub/michael-ai";
  systemctl = lib.getExe' config.systemd.package "systemctl";
  tailscale = lib.getExe config.services.tailscale.package;

  michael-ai-web = pkgs.writeShellApplication {
    name = "michael-ai-web";
    runtimeInputs = with pkgs; [
      bun
      coreutils
      findutils
      git
      gnutar
    ];
    text = ''
      clone=${lib.escapeShellArg clone}

      rev=$(git -C "$clone" rev-parse --verify 'origin/master^{commit}')
      app="$STATE_DIRECTORY/$rev"

      if [ ! -e "$app/.built" ]; then
        find "$STATE_DIRECTORY" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
        mkdir "$app"
        git -C "$clone" archive "$rev" | tar -x -C "$app"
        (cd "$app" && bun install --frozen-lockfile --ignore-scripts)
        (cd "$app/web" && bun run build)
        touch "$app/.built"
      fi

      cd "$app/web"
      exec bun run start
    '';
  };
in
{
  systemd.services.michael-ai-web = {
    description = "michael-ai web UI";
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    environment = {
      HOST = "127.0.0.1";
      PORT = toString port;
    };
    serviceConfig = {
      # The app reads Michael's sessions from HOME, which systemd sets from User.
      User = username;
      StateDirectory = "michael-ai-web";
      ExecStart = lib.getExe michael-ai-web;
      Restart = "always";
      RestartSec = 10;
    };
  };

  # try-restart leaves a service Michael stopped by hand stopped.
  systemd.paths.michael-ai-web-deploy = {
    description = "Redeploy the michael-ai web UI when origin/master moves";
    wantedBy = [ "multi-user.target" ];
    pathConfig.PathChanged = "${clone}/.git/refs/remotes/origin/master";
  };

  systemd.services.michael-ai-web-deploy = {
    description = "Redeploy the michael-ai web UI";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${systemctl} try-restart michael-ai-web.service";
    };
  };

  # Serve listens only on the tailnet, and its HTTPS cert makes the page a secure
  # context, which the UI's clipboard copy needs. services.tailscale.serve is not
  # an option here, since it only configures Tailscale Services (`svc:` names).
  systemd.services.tailscale-serve-michael-ai-web = {
    description = "Serve the michael-ai web UI on the tailnet";
    wants = [ "tailscaled.service" ];
    after = [
      "tailscaled.service"
      "tailscaled-set.service"
    ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${tailscale} serve --bg --yes --https=443 http://127.0.0.1:${toString port}";
      ExecStop = "${tailscale} serve --https=443 off";
      # tailscaled may not be connected yet at boot.
      Restart = "on-failure";
      RestartSec = 5;
    };
  };
}
