{ lib, ... }:

{
  networking = {
    hostName = "nixos";
    # Configure network connections interactively with nmcli or nmtui.
    networkmanager.enable = true;

    # Reachable over Tailscale, not from the LAN or internet.
    firewall.interfaces."tailscale0".allowedTCPPorts = [
      4533 # navidrome
      25565 # minecraft lan
    ];
  };

  services = {
    tailscale = {
      enable = true;
      extraSetFlags = [ "--operator=fred" ];
    };
    openssh.enable = true;
    mullvad-vpn.enable = true;
  };

  # Don't autostart mullvad-daemon at boot; it's started on-demand by the
  # `mullvad` fish wrapper (which also stops tailscaled to avoid routing conflicts).
  systemd.services.mullvad-daemon.wantedBy = lib.mkForce [ ];
}
