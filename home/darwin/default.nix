{ lib, pkgs, ... }:

let
  ghosttySettings = {
    theme = "TokyoNight Night";
    font-size = 15;
    confirm-close-surface = false;
    clipboard-read = "allow";
    clipboard-write = "allow";
    background-opacity = 1;
    background-blur = false;
    unfocused-split-opacity = 1;
    alpha-blending = "linear-corrected";
    bold-color = "bright";
    faint-opacity = 0.5;
    auto-update = "download";
  };

  ghosttyKeybinds = [
    # Send Ctrl-S so Cmd-S triggers Neovim's existing save mapping.
    "super+s=text:\\x13"
  ];

  formatGhosttyValue =
    value: if builtins.isBool value then lib.boolToString value else toString value;

  ghosttyConfig =
    lib.concatStringsSep "\n" (
      lib.mapAttrsToList (name: value: "${name} = ${formatGhosttyValue value}") ghosttySettings
      ++ map (keybind: "keybind = ${keybind}") ghosttyKeybinds
    )
    + "\n";

  codexDefaults = {
    SUEnableAutomaticChecks = true;
    SUAutomaticallyUpdate = true;
  };
in
{
  imports = [
    ./colima.nix
    ./flashspace.nix
    ./herdr.nix
    ./home-video-organizer.nix
    ./packages.nix
    ./rex.nix
    ./sentry.nix
    ./shell.nix
  ];

  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 3600;
    maxCacheTtl = 7200;
    pinentry.package = pkgs.pinentry_mac;
    enableSshSupport = false;
    enableZshIntegration = true;
  };

  home.file."Library/Application Support/com.mitchellh.ghostty/config.ghostty" = {
    force = true;
    text = ghosttyConfig;
  };

  # Let self-updating casks use their signed in-app updater instead of having
  # Homebrew replace their app bundles from the terminal that launched a rebuild.
  home.file.".homebrew/brew.env".text = ''
    HOMEBREW_NO_UPGRADE_AUTO_UPDATES_CASKS=1
  '';

  targets.darwin.defaults."com.openai.codex" = codexDefaults;

  programs.chrome-devtools.settings.autoConnect = true;

  home.activation.defaultBrowser = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if /usr/bin/open -Ra "Google Chrome" >/dev/null 2>&1; then
      ${pkgs.duti}/bin/duti -s com.google.Chrome http
    else
      echo "Google Chrome is not installed; skipping default browser setup." >&2
    fi
  '';

  home.activation.defaultMail = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${pkgs.duti}/bin/duti -s com.apple.mail mailto
  '';
}
