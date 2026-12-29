{ pkgs, ... }:

# Streams games from this machine to brittmej (Moonlight, over Tailscale), so
# shared-screen co-op works with her controller as player 2.
#
# Off until needed, because a paired client can see and control this desktop:
#   systemctl --user start sunshine    (and stop when done)
# Pairing, once: https://localhost:47990 → create a login → PIN, and type the
# PIN Moonlight shows on her side.
{
  services.sunshine = {
    enable = true;
    autoStart = false;
    capSysAdmin = true; # KMS screen capture on Wayland
    # NVENC needs CUDA, which nixpkgs leaves out, so this compiles locally.
    package = pkgs.sunshine.override { cudaSupport = true; };
  };

  # Moonlight connects by hostname, so skip the LAN discovery the module enables.
  services.avahi.enable = false;

  # Tailscale only. The web UI (47990) stays local, so it isn't listed.
  networking.firewall.interfaces."tailscale0" = {
    allowedTCPPorts = [
      47984 # HTTPS
      47989 # HTTP
      48010 # RTSP
    ];
    allowedUDPPorts = [
      47998 # video
      47999 # control and input
      48000 # audio
      48002 # microphone
      48010 # RTSP
    ];
  };
}
