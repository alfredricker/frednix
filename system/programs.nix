{ pkgs, ... }:

{
  # --- PROGRAMS ---
  programs = {
    # Umbriel + Noctalia desktop and Noctalia greeter (penumbra flake); fonts,
    # icons and Luciole from the brittfred flake. Config in
    # home/programs/{umbriel,noctalia}.nix; themes in
    # ~/Projects/nix/brittfred-themes.
    penumbra = {
      enable = true;
      users = [ "fred" ];
    };
    niri.enable = true; # fallback session, pick it on the login screen
    fish.enable = true; # needed to add fish to /etc/shells
    # browsers
    firefox.enable = true;
    # Some programs need SUID wrappers, can be configured further or are
    # started in user sessions.
    mtr.enable = true;
    # allow dynamically linked libraries (for poetry to run smoothly)
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        # OpenGL loader; the actual NVIDIA/Mesa drivers come from hardware.graphics
        libGL

        # Wayland backend for GLFW (what you'll use under niri)
        wayland # libwayland-client, -cursor, -egl
        libxkbcommon
        libdecor # optional: window decorations

        # X11 backend (optional fallback via Xwayland, PYGLFW_LIBRARY_VARIANT=x11)
        libx11
        libxcursor
        libxrandr
        libxi
        libxinerama
        libxext
        libxrender
        libxxf86vm
      ];
    };
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gnome ];
    config.common.default = "gnome";
  };

  # Screen recording for Noctalia's screen_recorder plugin
  # (home/programs/noctalia.nix). The module also installs setcap wrappers so
  # capturing the focused monitor works without a portal prompt.
  programs.gpu-screen-recorder.enable = true;

  # Calendar files open Google Calendar (a Chromium app window, defined in
  # home/programs/noctalia.nix). Right-clicking a day in Noctalia's calendar
  # launches this, which is how events get added. Set here, in
  # /etc/xdg/mimeapps.list, because ~/.config/mimeapps.list is written by apps.
  xdg.mime.defaultApplications."text/calendar" = "google-calendar.desktop";

  # Chromium's toolbar color follows the penumbra theme: Noctalia renders the
  # BrowserThemeColor policy into this file (home/programs/noctalia.nix), so
  # it must exist and be writable by fred. `f` never overwrites the color
  # Noctalia wrote. Chromium shows "managed by your organization" for it.
  systemd.tmpfiles.settings."10-penumbra-chromium" = {
    "/etc/chromium/policies/managed".d = {
      mode = "0755";
      user = "root";
      group = "root";
    };
    "/etc/chromium/policies/managed/penumbra-color.json".f = {
      mode = "0644";
      user = "fred";
      group = "users";
      argument = "{}";
    };
  };
}
