{
  config,
  lib,
  pkgs,
  ...
}:

let
  home = config.home.homeDirectory;
  clone = "${home}/GitHub/home-video-organizer";
  state = "${home}/Library/Application Support/home-video-organizer-server";
  dataDir = "${home}/Library/Application Support/Home Video Organizer";
  signInClient = "${dataDir}/sign-in.json";
  port = 4321;
  httpsPort = 8443;
  serverLog = "${home}/Library/Logs/home-video-organizer.log";
  deployLog = "${home}/Library/Logs/home-video-organizer-deploy.log";
  serverLabel = config.launchd.agents.home-video-organizer.config.Label;

  server = pkgs.writeShellApplication {
    name = "home-video-organizer-server";
    runtimeInputs = [ pkgs.bun ];
    text = ''
      state=${lib.escapeShellArg state}

      rev=$(<"$state/current")
      cd "$state/$rev"
      exec bun run start
    '';
  };

  deploy = pkgs.writeShellApplication {
    name = "home-video-organizer-deploy";
    runtimeInputs = with pkgs; [
      bun
      coreutils
      findutils
      git
      gnutar
    ];
    text = ''
      clone=${lib.escapeShellArg clone}
      state=${lib.escapeShellArg state}

      git -C "$clone" fetch --quiet origin master
      rev=$(git -C "$clone" rev-parse --verify 'origin/master^{commit}')

      mkdir -p "$state"
      current=
      if [ -f "$state/current" ]; then
        current=$(<"$state/current")
      fi
      if [ "$rev" = "$current" ]; then
        exit 0
      fi

      find "$state" -mindepth 1 -maxdepth 1 ! -name current ! -name "$current" -exec rm -rf {} +

      app="$state/$rev"
      mkdir "$app"
      git -C "$clone" archive "$rev" | tar -x -C "$app"
      if [ -d "$state/$current/bin" ]; then
        cp -R "$state/$current/bin" "$app/"
      fi
      (cd "$app" && bun install --frozen-lockfile)

      printf '%s' "$rev" > "$state/current.tmp"
      mv "$state/current.tmp" "$state/current"

      /bin/launchctl kickstart -k "gui/$(id -u)/${serverLabel}"
    '';
  };

  # The Tailscale app's binary starts its GUI, not the CLI, when launchd is its
  # parent. Running it from this script keeps the shell as its parent.
  tailnet = pkgs.writeShellApplication {
    name = "home-video-organizer-tailnet";
    text = ''
      /Applications/Tailscale.app/Contents/MacOS/Tailscale serve --bg --yes --https=${toString httpsPort} http://127.0.0.1:${toString port}
    '';
  };
in
{
  launchd.agents.home-video-organizer = {
    enable = true;
    config = {
      ProgramArguments = [ (lib.getExe server) ];
      KeepAlive.PathState.${signInClient} = true;
      EnvironmentVariables = {
        PORT = toString port;
        NO_OPEN = "1";
        HVO_PUBLIC_ORIGIN = "https://michaels-macbook-pro.char-snares.ts.net:${toString httpsPort}";
        HVO_ADMIN_EMAIL = "mlyon360@gmail.com";
        HVO_SIGN_IN_CLIENT = signInClient;
      };
      StandardOutPath = serverLog;
      StandardErrorPath = serverLog;
    };
  };

  launchd.agents.home-video-organizer-deploy = {
    enable = true;
    config = {
      ProgramArguments = [ (lib.getExe deploy) ];
      StartInterval = 300;
      RunAtLoad = true;
      ProcessType = "Background";
      EnvironmentVariables.HOME = home;
      StandardOutPath = deployLog;
      StandardErrorPath = deployLog;
    };
  };

  launchd.agents.home-video-organizer-tailnet = {
    enable = true;
    config = {
      ProgramArguments = [ (lib.getExe tailnet) ];
      RunAtLoad = true;
      KeepAlive.SuccessfulExit = false;
      StandardOutPath = deployLog;
      StandardErrorPath = deployLog;
    };
  };
}
