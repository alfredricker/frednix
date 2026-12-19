{ config, lib, ... }:

# Noctalia shell: bar, launcher, notifications, OSDs, lock screen, wallpaper
# and desktop widgets. Started by Umbriel (general.autostart).
# Written to ~/.config/noctalia/config.toml and validated at build time.
# Changes made in the settings GUI (Mod+Comma) or the widget editor go to
# ~/.local/state/noctalia/settings.toml and override these values.
# Reference: https://docs.noctalia.dev/noctalia/
let
  output = "HDMI-A-3"; # Samsung LS27D39x, 1920x1080

  # Desktop dashboard, in logical pixels on a 1920x1080 output. Widgets sit on
  # the Bottom layer, so they show on any workspace with no windows covering
  # them. Rearrange with `noctalia msg desktop-widgets-toggle-edit`.
  widget = type: cx: cy: w: h: settings: {
    inherit
      type
      output
      cx
      cy
      settings
      ;
    box_width = w;
    box_height = h;
  };

  sysmon = cy: stat: stat2: {
    type = "sysmon";
    inherit output cy;
    cx = 1420.0;
    box_width = 400.0;
    box_height = 64.0;
    settings = {
      display = "graph";
      inherit stat stat2;
      show_label = true;
    };
  };
in
{
  programs.noctalia = {
    enable = true;

    settings = {
      # Colors, font and default wallpaper come from stylix's noctalia target
      # (palette built from the current base16 theme). Stylix only defines a
      # dark palette but picks "light" unless polarity is set, so force dark.
      theme.mode = lib.mkForce "dark";

      shell = {
        telemetry_enabled = false;
        polkit_agent = true; # nothing else provides one
      };

      wallpaper = {
        enabled = true;
        fill_mode = "crop";
        directory = "${config.home.homeDirectory}/Projects/nix/dotfiles-refs/walls";
      };

      # Location comes from your IP (like the old wttr.in waybar module); the
      # lookup goes through noctalia.dev, weather data from Open-Meteo.
      location.auto_locate = true;
      weather = {
        enabled = true;
        unit = "fahrenheit";
      };

      # The monitor's brightness is set over DDC (was ddcutil binds in niri).
      brightness.enable_ddcutil = true;

      bar.main = {
        position = "top";
        start = [
          "launcher"
          "workspaces"
        ];
        center = [ "clock" ];
        end = [
          "media"
          "tray"
          "notifications"
          "network"
          "bluetooth"
          "volume"
          "brightness"
          "control-center"
          "session"
        ];
      };

      desktop_widgets = {
        enabled = true;
        widget_order = [
          "clock_main"
          "weather_main"
          "media_main"
          "sysmon_cpu"
          "sysmon_gpu"
          "sysmon_ram"
          "sysmon_net"
        ];

        widget = {
          clock_main = widget "clock" 960.0 330.0 520.0 170.0 {
            clock_style = "digital";
            format = "{:%H:%M}";
            center_text = true;
            background = false;
            shadow = true;
          };

          weather_main = widget "weather" 500.0 720.0 400.0 300.0 {
            show_forecast = true;
            forecast_days = 4;
          };

          media_main = widget "media_player" 960.0 720.0 420.0 300.0 {
            layout = "vertical";
            album_art_background = true;
            audio_visualizer = true;
            hide_when_no_media = false;
          };

          # PC info: four stacked graphs to the right
          sysmon_cpu = sysmon 609.0 "cpu_usage" "cpu_temp";
          sysmon_gpu = sysmon 683.0 "gpu_usage" "gpu_temp";
          sysmon_ram = sysmon 757.0 "ram_pct" "swap_pct";
          sysmon_net = sysmon 831.0 "net_rx" "net_tx";
        };
      };
    };
  };
}
