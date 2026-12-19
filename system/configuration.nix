# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./boot.nix
    ./programs.nix
    ./programs/steam.nix
    ./navidrome.nix
    inputs.musnix.nixosModules.musnix
  ];

  # SETTINGS
  # --- ENABLE FLAKES ---
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  # allow sudo users to use nix channels
  nix.settings.allowed-users = [ "@wheel" ];
  # Prebuilt Umbriel / Noctalia binaries
  nix.settings.extra-substituters = [ "https://noctalia.cachix.org" ];
  nix.settings.extra-trusted-public-keys = [
    "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
  ];
  # Limit CPU usage during builds to keep system responsive
  nix.settings.max-jobs = 4;
  nix.settings.cores = 4;
  environment.sessionVariables = {
    WLR_NO_HARDWARE_CURSORS = "1";
    NIXOS_OZONE_WL = "1";
    _JAVA_AWT_WM_NONREPARENTING = "1";
  };

  # --- MUSNIX ---
  musnix = {
    enable = true;
    kernel.realtime = true;
    rtirq.enable = true;
  };
  # ntsync: kernel NT sync primitives; Wine 11 uses /dev/ntsync automatically
  # (lower CPU overhead for FL Studio / Windows plugins under Wine).
  boot.kernelModules = [ "ntsync" ];
  services.udev.extraRules = ''
    KERNEL=="ntsync", GROUP="audio", MODE="0660"
  '';

  # --- NIXPKGS ---
  nixpkgs.config.allowUnfree = true;
  # nixpkgs.config.cudaSupport = true;
  nixpkgs.config.permittedInsecurePackages = [
    "openssl-1.1.1w"
    # bitwarden-desktop currently bundles an EOL Electron release
    "electron-39.8.10"
  ];

  # --- NIX INDEX (command-not-found replacement) ---
  programs.nix-index-database.comma.enable = true;
  programs.command-not-found.enable = false;

  # --- VIRTUALISATION ---
  virtualisation.docker.enable = true;

  # --- BLUETOOTH ---
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  hardware.i2c.enable = true;
  hardware.xpadneo.enable = true;
  services.blueman.enable = true;

  # --- SERVICES ---
  services = {
    xserver = {
      # enable the x11 windowing system
      enable = true;
      # Load Nvidia driver for xorg and wayland
      videoDrivers = [ "nvidia" ];
      xkb = {
        layout = "us";
        variant = "";
      };
    };
    # TAILSCALE SERVER
    tailscale = {
      enable = true;
      extraSetFlags = [ "--operator=fred" ];
    };
    # AUDIO
    pipewire = {
      enable = true;
      pulse.enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      # jack.enable is deprecated (global LD_LIBRARY_PATH); JACK clients use
      # `pw-jack <app>` instead. fl-studio.nix sets up libjack itself.
    };
    # PRINTING
    printing.enable = true;
    # MISC
    gvfs.enable = true; # allow trash, mounting, etc
    tumbler.enable = true; # generate image thumbnails
    openssh.enable = true;
    mullvad-vpn.enable = true;
  };

  # Don't autostart mullvad-daemon at boot; it's started on-demand by the
  # `mullvad` fish wrapper (which also stops tailscaled to avoid routing conflicts).
  systemd.services.mullvad-daemon.wantedBy = lib.mkForce [ ];

  # --- HARDWARE SETTINGS ---
  hardware.enableRedistributableFirmware = true;
  # Enable OpenGL + Vulkan
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      vulkan-loader
      vulkan-validation-layers
    ];
  };
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    # saw 5070 Ti in https://github.com/NVIDIA/open-gpu-kernel-modules#compatible-gpus
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # --- NETWORKING ---
  # -- network hostname --
  networking.hostName = "nixos"; # Define your hostname.
  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Set your time zone (fallback; automatic-timezoned overrides this based on location).
  time.timeZone = lib.mkDefault "America/Los_Angeles";

  # Automatically keep the timezone in sync with location via geoclue2.
  services.geoclue2.enable = true;
  services.automatic-timezoned.enable = true;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.fred = {
    isNormalUser = true;
    description = "fred";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "audio"
      "jackaudio"
      "i2c"
    ]; # Enable ‘sudo’ for the user.
    shell = pkgs.fish;
    packages = with pkgs; [
      tree
    ];
  };

  # system fonts available
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    wqy_zenhei
  ];

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    wget
    tcpdump
    libnotify
    btop
    git
    cudatoolkit
    vulkan-tools
    xdg-utils
    pciutils
    usbutils
    mpv # video player
  ];

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "25.11"; # Did you read the comment?

}
