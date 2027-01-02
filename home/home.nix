{ config, pkgs, ... }:

{
  imports = [
    ./packages.nix
    ./programs/umbriel.nix
    ./programs/noctalia.nix
    ./programs/luciole.nix
    ./programs/niri.nix # fallback session
    ./programs/ghostty.nix
    ./programs/bottom.nix
    ./programs/fish.nix
    ./programs/starship.nix
    ./programs/vscode.nix
    ./programs/fl-studio.nix
    ./programs/yabridge.nix
    ./programs/splice.nix
    ./programs/pengvin.nix
    ./programs/brightdata.nix
    ./programs/eden.nix
  ];

  home.username = "fred";
  home.homeDirectory = "/home/fred";
  home.stateVersion = "25.11";
  home.pointerCursor = {
    enable = true;
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 16;
  };

  home.shellAliases = {
    rmf = "command rm -rfI";
    rm = "trash-put";
    setmeta = "/home/fred/Media/Music/scripts/set_metadata.py";
    randomizetracks = "/home/fred/Media/Music/scripts/randomize_tracks.py";
  };

  programs.home-manager.enable = true;

  # Install scripts from the repo into ~/.local/bin
  home.file.".local/bin/compress" = {
    source = ../scripts/compress;
    executable = true;
  };

  # Logging in unlocks the "login" keyring with your password, so make it the
  # default: apps then save there and never prompt. (Old secrets were moved
  # over from Default_keyring; its file is in ~/.local/share/keyrings/backup.)
  xdg.dataFile."keyrings/default" = {
    text = "login";
    force = true;
  };

  # Colors for the desktop and apps come from the penumbra theme through
  # Noctalia's templates (GTK, Qt, Ghostty, Umbriel, Luciole). Stylix only
  # sets fonts, plus Neovim's and niri's colors from the Noctalia scheme below.
  stylix = {
    enable = true;
    autoEnable = false;
    # Overlays set nixpkgs.overlays, which home-manager forbids with useGlobalPkgs.
    overlays.enable = false;
    base16Scheme = {
      scheme = "Noctalia";
      author = "noctalia";
      base00 = "070722"; # background
      base01 = "11112d"; # darker surface
      base02 = "21215F"; # selection / highlight bg
      base03 = "7c80b4"; # muted / comments
      base04 = "b8bfe8"; # light muted fg
      base05 = "f3edf7"; # main foreground
      base06 = "eff0ff"; # lighter fg
      base07 = "ffffff"; # brightest
      base08 = "FD4663"; # red / error
      base09 = "ffb86c"; # orange
      base0A = "fff59b"; # yellow accent
      base0B = "9BFECE"; # cyan / green
      base0C = "9BFECE"; # cyan
      base0D = "a9aefe"; # lavender / blue (primary accent)
      base0E = "c4a7ff"; # purple
      base0F = "FD4663"; # dark red
    };
    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font Mono";
      };
      sansSerif = {
        package = pkgs.inter;
        name = "Inter";
      };
      serif = {
        package = pkgs.liberation_ttf;
        name = "Liberation Serif";
      };
      sizes = {
        terminal = 13;
        applications = 12;
        desktop = 12;
        popups = 12;
      };
    };
    targets = {
      font-packages.enable = true;
      fontconfig.enable = true;
      nixvim.enable = true;
    };
  };
}
