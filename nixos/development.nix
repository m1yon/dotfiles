{ pkgs, ... }:

{
  # nix-ld provides a compatibility layer for dynamically linked binaries, such
  # as the t3 runtime that home/linux/programs/t3code.nix downloads and the
  # chrome-headless-shell that t3 downloads for its preview browser.
  programs.nix-ld.enable = true;

  # The nix-ld module defines its default libraries in its own config, so this
  # list adds to them. These are the libraries chrome-headless-shell links that
  # the defaults lack. alsa-lib is here so the browser does not depend on the
  # LD_LIBRARY_PATH that nixos/audio.nix sets.
  programs.nix-ld.libraries = with pkgs; [
    alsa-lib
    at-spi2-core
    dbus
    expat
    glib
    libgbm
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    nspr
    nss
  ];
}
