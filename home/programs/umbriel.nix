{ config, ... }:

# Umbriel compositor. Written to ~/.config/umbriel/config.toml; most changes
# apply live on save. Reference: https://docs.noctalia.dev/umbriel/
# Check a running config with `umbriel config validate`, list windows (to find
# app ids for rules) with `umbriel windows`.
let
  c = config.lib.stylix.colors;

  # Defining [keybinds] replaces Umbriel's built-in set, so every bind lives here.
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
  programs.umbriel.enable = true;

  programs.umbriel.settings = {
    general = {
      autostart = [ "noctalia" ];
    };

    appearance = {
      prefer_no_csd = true;
      border_width = 1;
      corner_radius = 10;
      blur.radius = 3;
    };

    colors = {
      shadow = "#00000070";
      border = {
        focused = "#${c.base0D}80";
        unfocused = "#${c.base01}FF";
      };
    };

    input.keyboard.numlock_toggle = true;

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

      # Noctalia shell
      "Mod+Space" = noctalia "panel-toggle launcher";
      "Mod+S" = noctalia "panel-toggle control-center";
      "Mod+Comma" = noctalia "settings-toggle";
      "Mod+Shift+W" = noctalia "panel-toggle wallpaper";
      "Mod+Shift+Space" = noctalia "bar-toggle";
      "Mod+Shift+X" = noctalia "notification-clear-active";
      "Mod+Escape" = noctalia "session lock";

      # Session / windows
      "Mod+W" = {
        action = "window-close";
        repeat = false;
      };
      "Mod+Shift+E" = "session-quit";
      "Mod+Shift+F" = {
        action = "window-toggle-fullscreen";
        repeat = false;
      };
      "Mod+V" = {
        action = "window-toggle-floating";
        repeat = false;
      };
      "Mod+Tab" = {
        action = "overview-toggle";
        repeat = false;
      };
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

      # Workspaces
      "Mod+1" = "workspace-switch --index 1";
      "Mod+2" = "workspace-switch --index 2";
      "Mod+3" = "workspace-switch --index 3";
      "Mod+Shift+Down" = "window-move-to-workspace-next";
      "Mod+Shift+Up" = "window-move-to-workspace-previous";

      # Volume / media through Noctalia so its OSD shows
      "XF86AudioRaiseVolume" = {
        action = noctalia "volume-up 2";
        allow_when_locked = true;
      };
      "XF86AudioLowerVolume" = {
        action = noctalia "volume-down 2";
        allow_when_locked = true;
      };
      "XF86AudioMute" = {
        action = noctalia "volume-mute";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioPlay" = {
        action = noctalia "media toggle";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioNext" = {
        action = noctalia "media next";
        allow_when_locked = true;
      };
      "XF86AudioPrev" = {
        action = noctalia "media previous";
        allow_when_locked = true;
      };

      # Monitor brightness over DDC (Noctalia's ddcutil backend)
      "Mod+F2" = noctalia "brightness-up 10";
      "Mod+F3" = noctalia "brightness-down 10";
    };

    # Later rules override earlier ones.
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
        # plugins) floats, takes focus, and stays square so Wine's drawn
        # edges line up.
        match.app_id = flAny;
        default_floating = true;
        default_focused = true;
        corner_radius = 0;
      }
      {
        # ...except the main window: tile it maximized, and keep Wine's
        # fullscreen request inside the tile so dialogs float above it.
        match = flMain;
        default_floating = false;
        default_maximize = true;
        windowed_fullscreen = true;
      }
      {
        # Noctalia settings window
        match.app_id = "^dev.noctalia.Noctalia$";
        default_floating = true;
        default_floating_size_px = {
          width = 1020;
          height = 900;
        };
      }
      {
        match.app_id = "^dev.noctalia.UmbrielSharePicker$";
        default_floating = true;
        default_floating_size_px = {
          width = 800;
          height = 600;
        };
      }
      {
        match.title = "^(Picture-in-Picture|Picture in picture)$";
        default_floating = true;
        default_position = {
          x = 20;
          y = 20;
          anchor = "bottom_right";
        };
      }
    ];

    # Blur behind Noctalia's bar, panels and desktop widgets.
    layer_rule = [
      {
        match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
        blur = true;
        blur_ignore_alpha = 0.4;
        blur_popups = true;
      }
      {
        match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
        blur_optimized = false;
      }
    ];
  };
}
