{ lib, pkgs, ... }:

let
  # SSH and T3 Code. Both listen on every interface.
  tailnetOnlyPorts = "{ 22, 3773 }";

  # macOS's pf matches exact interface names only. A family name such as `en`
  # loads without an error and never matches.
  localInterfaces =
    map (n: "en${toString n}") (lib.range 0 15)
    ++ map (n: "bridge${toString n}") (lib.range 0 3)
    ++ [
      "ap1"
      "awdl0"
      "llw0"
    ];

  # Only block rules: a `pass quick` would skip the rules of a VPN's kill switch.
  tailnetOnlyRules = pkgs.writeText "tailnet-only.pf.conf" ''
    table <tailnet> const { 100.64.0.0/10, fd7a:115c:a1e0::/48 }
    block drop in quick on ! lo0 proto tcp from ! <tailnet> to any port ${tailnetOnlyPorts}

    # Some networks hand out addresses in Tailscale's IPv4 range.
    block drop in quick on { ${lib.concatStringsSep ", " localInterfaces} } proto tcp to any port ${tailnetOnlyPorts}
  '';
in
{
  networking.applicationFirewall = {
    enable = true;
    enableStealthMode = true;
  };

  # Turning on the firewall and stealth mode together can leave stealth mode
  # saved as on but not applied. The kernel setting shows whether it applied.
  system.activationScripts.networking.text = lib.mkAfter ''
    stealthApplied() {
      /bin/sleep 2
      [ "$(/usr/sbin/sysctl -n net.inet.tcp.blackhole)" != 0 ]
    }

    if ! stealthApplied; then
      /usr/libexec/ApplicationFirewall/socketfilterfw --setstealthmode off
      /bin/sleep 2
      /usr/libexec/ApplicationFirewall/socketfilterfw --setstealthmode on
      stealthApplied || echo "Stealth mode is on but not applied; restart the Mac." >&2
    fi
  '';

  # With UsePAM, sshd still asks for the password through keyboard-interactive
  # when only PasswordAuthentication is off.
  services.openssh.extraConfig = ''
    PasswordAuthentication no
    KbdInteractiveAuthentication no
  '';

  # The application firewall allows or blocks whole apps, so pf limits the ports.
  launchd.daemons.tailnet-only-ports = {
    script = ''
      set -eu

      # The stock /etc/pf.conf evaluates every anchor under com.apple/, so these
      # rules load without replacing it or another tool's rules.
      if ! /sbin/pfctl -s rules 2>/dev/null | /usr/bin/grep -q '^anchor "com\.apple/\*"'; then
        /sbin/pfctl -f /etc/pf.conf
      fi
      /sbin/pfctl -a com.apple/100.tailnet-only -f ${tailnetOnlyRules}

      if ! /sbin/pfctl -s info 2>/dev/null | /usr/bin/grep -q '^Status: Enabled'; then
        /sbin/pfctl -E
      fi
    '';
    serviceConfig = {
      RunAtLoad = true;
      # VPN apps and macOS can turn pf off or reload its rules.
      StartInterval = 60;
    };
  };
}
