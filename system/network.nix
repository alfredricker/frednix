{ ... }:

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
    # Lets Tailscale (MagicDNS, exit nodes) and NetworkManager share DNS cleanly.
    resolved.enable = true;
    openssh.enable = true;
  };
}
