{ ... }:

# Umbriel compositor: fred's binds, layout and app rules. The shared base
# (Noctalia binds, media keys, workspaces, dialog rules) comes from penumbra's
# nix/base.nix, and the window look (borders, title bars, blur, animations)
# from the current theme's frame, so neither is set here.
# Written to ~/.config/umbriel/config.toml; changes apply live on save.
# Reference: https://docs.noctalia.dev/umbriel/
# Check a running config with `umbriel config validate`, list windows (to find
# app ids for rules) with `umbriel windows`.
let
  noctalia = cmd: "spawn noctalia msg ${cmd}";

  # Umbriel regexes are ECMAScript: no inline (?i), so list case variants.
  flMain = {
    app_id = "^fl64\\.exe$";
    title = "FL Studio 20[0-9][0-9]";
  };
  flAny = [
    "^(fl64|ilbridge|ilminihostbridge64)\\.exe$"
    "^(FL64|ILBridge|ILMinihostBridge64)\\.exe$"
  ];
in
{
  programs.umbriel.settings = {
    layout = {
      mode = "scrolling";
      gap = 8;
      extent_presets = [
        0.333
        0.5
        0.667
      ];
      scrolling = {
        default_extent_fraction = 0.5;
        center_focused = "on_overflow";
      };
    };

    # Top-left hot corner opens the workspace overview.
    hot_corners.top_left = {
      enabled = true;
      delay_ms = 500;
      action = "overview-open";
    };

    # Merged over the base binds; same key here wins.
    keybinds = {
      # Apps
      "Mod+Return" = {
        action = "spawn ghostty";
        repeat = false;
      };
      "Mod+B" = "spawn chromium";
      "Mod+O" = "spawn obsidian";
      "Mod+Shift+S" = "spawn slack";
      "Mod+M" = "spawn feishin";
      "Mod+T" = "spawn ghostty -e gotop";
      "Mod+C" = "spawn vscode";
      "Mod+F" = "spawn nautilus";
      "Mod+D" = "spawn discordcanary";
      "Mod+Shift+4" = "spawn screenshot";

      # Windows (scrolling layout)
      "Mod+Equal" = "window-modify-primary-extent +0.1";
      "Mod+Minus" = "window-modify-primary-extent -0.1";

      # Focus (Up/Down kept as they were in niri)
      "Mod+WheelUp" = "window-focus-left";
      "Mod+WheelDown" = "window-focus-right";
      "Mod+Left" = "window-focus-left";
      "Mod+Right" = "window-focus-right";
      "Mod+Up" = "window-focus-down";
      "Mod+Down" = "window-focus-up";

      # Move
      "Mod+Shift+H" = "column-move-left";
      "Mod+Shift+L" = "column-move-right";

      # Workspaces (Mod+1..9 come from the base)
      "Mod+Shift+Down" = "window-move-to-workspace-next";
      "Mod+Shift+Up" = "window-move-to-workspace-previous";

      # Monitor brightness over DDC (Noctalia's ddcutil backend)
      "Mod+F2" = noctalia "brightness-up 10";
      "Mod+F3" = noctalia "brightness-down 10";
    };

    # Added after the base and frame rules; later rules override earlier ones.
    window_rule = [
      { blur = true; }
      {
        match.app_id = "^chromium-browser$";
        default_scrolling_extent = 1.0;
        opacity = 0.93;
      }
      {
        match.app_id = "^discord";
        default_scrolling_extent = 0.6;
        opacity = 0.95;
      }
      {
        # FEISHIN
        match.app_id = "[Ff]eishin";
        default_scrolling_extent = 0.9;
        opacity = 0.95;
      }
      {
        # NEOVIM (terminal title match)
        match.title = "^nvim";
        default_scrolling_extent = 0.85;
        opacity = 0.95;
      }
      {
        match.app_id = [
          "^code$"
          "^nicotine$"
        ];
        default_scrolling_extent = 0.9;
        opacity = 0.95;
      }
      {
        match.app_id = "^[Ss]ynkopa$";
        default_scrolling_extent = 0.95;
      }
      {
        match.app_id = [
          "^Slack$"
          "^org\\.gnome\\.Nautilus$"
        ];
        opacity = 0.95;
      }
      {
        # FL STUDIO: every FL window (dialogs, plugin windows, bridged
        # plugins) floats, takes focus, and stays square with no title bar
        # (even under a frame that has them) so Wine's drawn edges line up.
        match.app_id = flAny;
        default_floating = true;
        default_focused = true;
        corner_radius = 0;
        title_bar = "off";
      }
      {
        # ...except the main window: tile it maximized, and keep Wine's
        # fullscreen request inside the tile so dialogs float above it.
        match = flMain;
        default_floating = false;
        default_maximize = true;
        windowed_fullscreen = true;
      }
    ];
  };
}
