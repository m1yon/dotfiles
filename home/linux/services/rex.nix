{ inputs, ... }:

{
  imports = [ inputs.rex.homeManagerModules.default ];

  services.rex.enable = true;

  # The SSH guard needs programs.ssh, but SOPS owns ~/.ssh/config.
  programs.rex.sshGuard = false;

  # A GNOME login imports these into the user manager. They make the login shells
  # Rex starts skip the files that put ~/.local/bin on PATH.
  systemd.user.services.rex.Service.UnsetEnvironment = [
    "__HM_SESS_VARS_SOURCED"
    "__HM_ZSH_SESS_VARS_SOURCED"
    "__NIXOS_SET_ENVIRONMENT_DONE"
  ];
}
