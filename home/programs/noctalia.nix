{ config, pkgs, ... }:

# Noctalia shell (bar, launcher, notifications, lock screen, wallpaper and
# desktop widgets) and penumbra, which switches themes at runtime.
#
# The shared base settings come from the brittfred flake (nix/home.nix in
# brittfred-themes). Palette, bar, dock, desktop widgets, wallpaper, font and
# the Umbriel window look come from the current theme in
# ~/Projects/nix/brittfred-themes:
#   penumbra list                 themes
#   penumbra apply cupertino      switch
#   penumbra set frame mac        change one piece
#   penumbra list fonts           fonts (penumbra set font geist)
#   penumbra current              what is applied
# Settings-GUI changes (Mod+Comma) go to ~/.local/state/noctalia/settings.toml
# and win over everything until the next theme change; keep them with
# `penumbra capture`.
# Reference: https://docs.noctalia.dev/noctalia/
{
  programs.penumbra = {
    enable = true;
    defaultTheme = "noctalia";

    # Edit themes in the working copy; commit and push to share them with
    # brittmej (her machine pulls hourly). Captures are saved there too.
    # (The brittfred flake sets this source's url.) More sources: add them
    # here, e.g. sources.other.url = "https://..."; or .path = inputs.x;
    sources.brittfred = {
      path = "${config.home.homeDirectory}/Projects/nix/brittfred-themes";
      autoUpdate = false;
    };
    captureTo = "brittfred";

    # Desktop widgets go here (Samsung LS27D39x).
    monitor = {
      name = "HDMI-A-3";
      width = 1920;
      height = 1080;
    };

    # ghostty.nix sets `theme = noctalia`, which this template writes.
    extraTemplates = [ "ghostty" ];
  };

  programs.noctalia.settings = {
    weather.unit = "imperial"; # metric | imperial

    # Chromium's toolbar color: the BrowserThemeColor policy, set to the
    # theme's surface color (the file is made writable in
    # system/programs.nix). A running Chromium is told to re-read its
    # policies; it reads them at start anyway.
    theme.templates.user.chromium = {
      input_path = "${pkgs.writeText "chromium-color.json" ''
        { "BrowserThemeColor": "{{ colors.surface.default.hex }}" }
      ''}";
      output_path = "/etc/chromium/policies/managed/penumbra-color.json";
      post_hook = "pgrep -x -u \"$USER\" chromium >/dev/null && timeout -k 1 5 chromium --refresh-platform-policy --no-startup-window >/dev/null 2>&1 || true";
    };

    # The monitor's brightness is set over DDC (Mod+F2 / Mod+F3).
    brightness.enable_ddcutil = true;

    # Official plugins install themselves from the official source when
    # enabled. Merged with penumbra's own entry (penumbra/picker).
    #   noctalia/bitwarden: `/bw` in the launcher searches the vault and
    #   copies fields, through `bw serve` on 127.0.0.1:8087. Log in once
    #   from `/bw` -> Log in (personal API key), or `bw login` in a shell.
    #   noctalia/screen_recorder: records with gpu-screen-recorder (enabled
    #   in system/programs.nix). Start/stop from its control-center tile
    #   (below) or Mod+Shift+5 (umbriel.nix); a
    #   `noctalia/screen_recorder:recorder` bar widget can go in a bars file.
    # The Settings GUI keeps its own list in ~/.local/state/noctalia/
    # settings.toml, which wins over this one: also run
    # `noctalia msg plugins enable <id>` once for a new plugin.
    # Control center tiles (Home shows up to 6). The defaults, with the
    # screen recorder in place of the power profile.
    control_center.shortcuts = map (type: { inherit type; }) [
      "wifi"
      "bluetooth"
      "caffeine"
      "nightlight"
      "notification"
      "screen_recorder"
    ];

    plugins.enabled = [
      "noctalia/bitwarden"
      "noctalia/screen_recorder"
    ];
  };

  # Calendar: events come from Google (account added once in Noctalia
  # Settings -> Calendar -> Accounts; Noctalia only reads them). Right-clicking
  # a day in the control center's calendar opens this app (the text/calendar
  # handler, system/programs.nix) to add or edit events.
  xdg.desktopEntries.google-calendar = {
    name = "Google Calendar";
    genericName = "Calendar";
    exec = "chromium --app=https://calendar.google.com/calendar/r";
    icon = "x-office-calendar";
    categories = [
      "Office"
      "Calendar"
    ];
    mimeType = [ "text/calendar" ];
  };

  # Bitwarden plugin: the CLI it drives, and wtype for its Autotype button.
  home.packages = with pkgs; [
    bitwarden-cli
    wtype
  ];
}
