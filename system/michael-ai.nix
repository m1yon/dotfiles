{
  lib,
  pkgs,
  username,
  homeDirectory,
  ...
}:

let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  clone = "${homeDirectory}/GitHub/michael-ai";

  # Activation runs as root. The clone is Michael's, and git finds his
  # credential helper through his HOME.
  asUser =
    if isDarwin then
      "/usr/bin/sudo -H -u ${lib.escapeShellArg username} --"
    else
      "${pkgs.util-linux}/bin/runuser -u ${lib.escapeShellArg username} -- env HOME=${lib.escapeShellArg homeDirectory}";

  installMichaelAi = pkgs.writeShellScript "install-michael-ai" ''
    set -eu
    export PATH=${
      lib.makeBinPath (
        [
          pkgs.bun
          pkgs.coreutils
        ]
        ++ lib.optionals (!isDarwin) [
          pkgs.util-linux
          pkgs.getent
        ]
      )
    }:$PATH

    if [ ! -e ${lib.escapeShellArg clone} ]; then
      if ! ${asUser} ${lib.getExe pkgs.git} clone https://github.com/m1yon/michael-ai.git ${lib.escapeShellArg clone}; then
        echo "michael-ai clone failed, so init did not run. The next rebuild retries." >&2
        exit 0
      fi
    fi

    exec ${lib.escapeShellArg clone}/bin/michael-ai init
  '';

  oldManagedSettings = "/Library/Application Support/ClaudeCode/managed-settings.d/dotfiles.json";
in
{
  config = lib.mkMerge [
    (lib.mkIf isDarwin {
      # nix-darwin runs only its fixed activation script names.
      system.activationScripts.postActivation.text = lib.mkAfter ''
        rm -f ${lib.escapeShellArg oldManagedSettings}

        echo "installing michael-ai..." >&2
        ${installMichaelAi}
      '';
    })

    (lib.mkIf (!isDarwin) {
      system.activationScripts.michael-ai = {
        deps = [
          "etc"
          "users"
        ];
        text = "${installMichaelAi}";
      };
    })
  ];
}
