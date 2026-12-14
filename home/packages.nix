{ config, pkgs, inputs, ... }:

let
  theme-switch = pkgs.writeShellScriptBin "theme-switch" ''
        themes="noctalia
    tokyo-night
    catppuccin-mocha
    gruvbox-dark
    nord"

        choice=$(echo "$themes" | ${pkgs.fzf}/bin/fzf \
          --reverse \
          --prompt="  Theme: " \
          --height=50% \
          --border=rounded \
          --header="Select a color theme" || true)

        [ -z "$choice" ] && exit 0

        printf '"%s"\n' "$choice" | sudo tee /etc/nixos/home/current-theme.nix > /dev/null
        echo "Switching to $choice, rebuilding..."
        sudo nixos-rebuild switch --flake /etc/nixos#nixos
  '';

  screenshot = pkgs.writeShellScriptBin "screenshot" ''
    dir="$HOME/Media/Pictures/screenshots"
    mkdir -p "$dir"
    file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

    ${pkgs.grim}/bin/grim -g "$(${pkgs.slurp}/bin/slurp)" "$file" || exit 0

    ${pkgs.wl-clipboard}/bin/wl-copy < "$file"
    ${pkgs.libnotify}/bin/notify-send "Screenshot saved" "$file"
  '';
in
{
  home.packages = with pkgs; [
    # Lean 4 theorem prover: binary toolchain with lean + lake (github:lenianiva/lean4-nix)
    inputs.lean4-nix.packages.${pkgs.stdenv.hostPlatform.system}.lean-bin.lean-all
    # APPS
    obs-studio
    discord
    monero-gui # cryptocurrency
    obsidian # markdown notes
    slack
    bitwarden-desktop # password manager
    signal-desktop # messenger

    # tor
    tor-browser

    # gaming
    modrinth-app # minecraft modding launcher
    jdk25 # java lib for minecraft on nix

    # music
    picard # metadata gui
    beets # metadata cli
    feishin # music player
    nicotine-plus # p2p files
    # music production - utilities
    crosspipe # PipeWire patchbay for routing audio/MIDI
    audacity # audio editing and sampling
    synkopa # FL-style DAW (github:alfredricker/synkopa-flake)
    larp # Xbox Series compat layer via Proton (flakes/larp): larp-setup, then larp <game.exe>
    # music production - plugins (Synkopa on Linux: VST3 instruments, VST3/LV2 effects)
    vital # wavetable synth, Serum-style
    surge-xt # hybrid synth + Surge XT Effects, large factory library
    odin2 # analog-style poly synth
    dragonfly-reverb # hall/room/plate/early-reflection reverbs
    airwindows-lv2 # huge effect collection (Galactic reverb, consoles, tape)
    lsp-plugins # EQs, compressors, limiters, analyzers
    chow-tape-model # tape saturation
    # digital art
    krita

    # ai
    codex # openai codex cli, via codex-cli-nix flake (updates faster than nixpkgs)
    claude-code # using a flake
    google-antigravity # agent IDE, via antigravity-nix flake
    google-antigravity-cli
    poppler-utils # allows reading of pdf files
    # agent cli that can connect to openrouter
    opencode

    # gaming
    umu-launcher

    # media sync for servers
    rsync
    cloudflared # cloudflare daemon for managing domains
    flirc

    # file manager
    nautilus

    # editors
    zed-editor
    gthumb # image editor

    # wayland utilities
    brightnessctl
    cliphist
    wl-clipboard
    wlsunset
    wlr-randr
    # niri doesn't support xwayland -- use xwayland satellite
    xwayland-satellite

    # cli replacements & tools
    bat
    eza
    fd
    xcp # fast copy
    ffmpeg
    ripgrep
    delta
    dust
    duf
    grc
    jq
    wl-clipboard
    zip
    unzip
    unrar
    android-tools
    gh # github cli

    # tui tools
    fastfetch
    gotop
    pulsemixer # pipewire/pulseaudio tui mixer

    # python
    poetry
    python3
    uv

    # dev tools
    nodejs
    yarn
    cmake
    gcc
    gnumake
    tree-sitter
    rustup
    cargo-audit
    go
    wails
    trash-cli
    pnpm
    dig # web request cli
    openssl

    # work tools
    awscli2
    mujoco

    # misc
    fzf
    theme-switch
    screenshot
    arp-scan
    grim
    slurp
    ddcutil # allows changing monitor brightness

    # fonts
    freefont_ttf

    # torrent
    transmission_4-gtk
  ];

  programs.chromium = {
    enable = true;
    extensions = [
      { id = "cjpalhdlnbpafiamejdnhcphjbkeiagm"; } # uBlock Origin
      { id = "nngceckbapebfimnlniiiahkandclblb"; } # Bitwarden
    ];
  };

  programs.git = {
    enable = true;
    settings = {
      merge.conflictstyle = "diff3";
      diff.colorMoved = "default";
      pull.ff = "only";
      push.autoSetupRemote = true;
      init.defaultBranch = "main";
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      side-by-side = true;
      line-numbers = true;
      true-color = "always";
    };
  };

  programs.helix = {
    enable = true;
    settings = {
      theme = "autumn_night_transparent";
      editor.cursor-shape = {
        normal = "block";
        insert = "bar";
        select = "underline";
      };
    };
    languages.language = [
      {
        name = "nix";
        auto-format = true;
        formatter.command = "${pkgs.nixfmt}/bin/nixfmt";
      }
    ];
    themes = {
      autumn_night_transparent = {
        "inherits" = "autumn_night";
        "ui.background" = { };
      };
    };
  };
}
