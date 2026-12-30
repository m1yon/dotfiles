{
  lib,
  pkgs,
  username,
  ...
}:

{
  time.timeZone = "America/Denver";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  services.displayManager.gdm = {
    enable = true;
    autoSuspend = false;
  };
  services.desktopManager.gnome.enable = true;

  # Michael's desktop has no seat, so the laptop's own screen and keyboard only ever reach GDM's login
  # prompt. This replaces an instance of GDM's own template, which requires gdm.service. NixOS masks that
  # unit in favor of display-manager.service. GDM's polkit rule accepts only this unit name and the gdm group.
  systemd.services."gnome-headless-session@${username}" = {
    description = "Headless GNOME session for ${username}";
    requires = [ "display-manager.service" ];
    partOf = [ "display-manager.service" ];
    after = [ "display-manager.service" ];
    wantedBy = [ "graphical.target" ];
    # Like display-manager.service, a rebuild must not end the desktop.
    restartIfChanged = false;
    # GDM refuses a second desktop for the same user, so keep trying until the first one is gone.
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      DynamicUser = true;
      Group = "gdm";
      ExecStart = "${pkgs.gdm}/libexec/gdm-new-session ${lib.escapeShellArg username} --headless";
      Restart = "always";
      RestartSec = 5;
    };
  };

  # The Nix config owns these settings, and both would prompt on first login.
  services.gnome.gnome-initial-setup.enable = false;
  environment.gnome.excludePackages = [ pkgs.gnome-tour ];

  # This machine is a remote worker, so it skips the screen reader, speech, and file indexing that GNOME enables by default.
  services.orca.enable = false;
  services.speechd.enable = false;
  services.gnome.localsearch.enable = false;

  environment.sessionVariables.TERMINAL = "ghostty";

  environment.systemPackages = with pkgs; [
    git
    psmisc
    jq
    unzip
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];
}
