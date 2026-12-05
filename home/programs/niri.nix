{
  config,
  pkgs,
  lib,
  ...
}:

let
  c = config.lib.stylix.colors;
in
{
  programs.niri.package = pkgs.niri;

  programs.niri.settings = {
    prefer-no-csd = true;

    layout = {
      gaps = 8;
      center-focused-column = "on-overflow";
      default-column-width = {
        proportion = 0.5;
      };

      border = {
        enable = true;
        width = 1;
        active.color = "#${c.base0D}80";
        inactive.color = "#${c.base01}";
        urgent.color = "#${c.base08}";
      };

      focus-ring.enable = false;

      shadow = {
        enable = true;
        spread = 4;
        color = "#00000070";
        inactive-color = "#00000040";
      };
    };

    window-rules = [
      {
        geometry-corner-radius = {
          top-left = 10.0;
          top-right = 10.0;
          bottom-left = 10.0;
          bottom-right = 10.0;
        };
        clip-to-geometry = true;
      }
      {
        matches = [ { app-id = "^chromium-browser$"; } ];
        default-column-width = {
          proportion = 1.0;
        };
        opacity = 0.93;
      }
      {
        matches = [ { app-id = "^discord"; } ];
        default-column-width = {
          proportion = 0.6;
        };
        opacity = 0.95;
      }
      {
        # FEISHIN
        matches = [ { app-id = "(?i)feishin"; } ];
        default-column-width = {
          proportion = 0.90;
        };
        opacity = 0.95;
      }
      {
        # NEOVIM (terminal title match)
        matches = [ { title = "^nvim"; } ];
        default-column-width = {
          proportion = 0.85;
        };
        opacity = 0.95;
      }
      {
        matches = [
          { app-id = "^code$"; }
          { app-id = "^nicotine$"; }
        ];
        default-column-width = {
          proportion = 0.9;
        };
        opacity = 0.95;
      }
      {
        matches = [
          { app-id = "^looking-glass-client$"; }
          { app-id = "(?i)^synkopa$"; }
        ];
        default-column-width = {
          proportion = 0.95;
        };
      }
      {
        # FL STUDIO (Wine via xwayland-satellite). Wine flags the maximized
        # main window as fullscreen, and niri draws floating windows *under*
        # fullscreen ones, so FL's dialogs opened hidden behind it. Deny the
        # fullscreen request and maximize the column instead.
        matches = [
          {
            app-id = "^fl64\\.exe$";
            title = "FL Studio 20[0-9][0-9]";
          }
        ];
        open-fullscreen = false;
        open-maximized = true;
        # Square, unclipped: keeps FL's drawn edges where Wine thinks they are.
        geometry-corner-radius = {
          top-left = 0.0;
          top-right = 0.0;
          bottom-left = 0.0;
          bottom-right = 0.0;
        };
        clip-to-geometry = false;
      }
      {
        # Every other FL window: dialogs, plugin windows, and bridged plugins
        # (ilbridge / ILMinihostBridge64 run as separate processes). Float them
        # and give them focus so they open on top, not behind the main window.
        matches = [ { app-id = "(?i)^(fl64|ilbridge|ilminihostbridge64)\\.exe$"; } ];
        excludes = [
          {
            app-id = "^fl64\\.exe$";
            title = "FL Studio 20[0-9][0-9]";
          }
        ];
        open-floating = true;
        open-focused = true;
        geometry-corner-radius = {
          top-left = 0.0;
          top-right = 0.0;
          bottom-left = 0.0;
          bottom-right = 0.0;
        };
        clip-to-geometry = false;
      }
      {
        matches = [
          { app-id = "^Slack$"; }
          { app-id = "^org\.gnome\.Nautilus$"; }
        ];
        opacity = 0.95;
      }
    ];

    spawn-at-startup = [
      { command = [ "awww-daemon" ]; }
      { command = [ "waybar" ]; }
    ];

    binds = with config.lib.niri.actions; {
      # Mod key is usually Super (Windows key)
      "Mod+Return".action = spawn "ghostty";
      "Mod+B".action = spawn "chromium";
      "Mod+O".action = spawn "obsidian";
      "Mod+Shift+S".action = spawn "slack";
      "Mod+M".action = spawn "feishin";
      "Mod+T".action = spawn "ghostty" "-e" "gotop";
      "Mod+C".action = spawn "vscode";
      "Mod+F".action = spawn "nautilus";
      "Mod+D".action = spawn "discordcanary";

      "Mod+W".action = close-window;
      "Mod+Shift+X".action = spawn "makoctl" "dismiss" "--all";
      "Mod+Shift+4".action = spawn "screenshot";
      "Mod+Shift+W".action = spawn "waypaper";
      "Mod+Shift+Space".action = spawn "sh" "-c" "pkill waybar || waybar";
      "Mod+Space".action = spawn "rofi" "-show" "drun";
      "Mod+equal".action = set-column-width "+10%";
      "Mod+minus".action = set-column-width "-10%";
      "Mod+Shift+E".action = quit;

      # Focus windows
      "Mod+WheelScrollUp".action = focus-column-left;
      "Mod+WheelScrollDown".action = focus-column-right;
      "Mod+Up".action = focus-window-down;
      "Mod+Down".action = focus-window-up;

      # Move windows
      "Mod+Shift+H".action = move-column-left;
      "Mod+Shift+L".action = move-column-right;

      # Volume
      "XF86AudioRaiseVolume".action = spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "2%+";
      "XF86AudioLowerVolume".action = spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "2%-";

      # Workspaces
      "Mod+1".action = focus-workspace 1;
      "Mod+2".action = focus-workspace 2;
      "Mod+3".action = focus-workspace 3;
      # Move focused window to adjacent workspace
      "Mod+Shift+Down".action = move-window-to-workspace-down;
      "Mod+Shift+Up".action = move-window-to-workspace-up;

      # Brightness
      "Mod+F2".action = spawn "ddcutil" "setvcp" "10" "+" "10";
      "Mod+F3".action = spawn "ddcutil" "setvcp" "10" "-" "10";
    };
  };
}
