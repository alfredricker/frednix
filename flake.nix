{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    stylix.url = "github:danth/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";
    niri-flake.url = "github:sodiboo/niri-flake";
    niri-flake.inputs.nixpkgs.follows = "nixpkgs";
    # Shared Umbriel + Noctalia desktop and runtime themes (also on brittmej).
    # Brings Umbriel, Noctalia, the greeter and Luciole itself. Only its own
    # nixpkgs follows ours: the Noctalia projects keep their pins so the
    # prebuilt binaries from noctalia.cachix.org match.
    penumbra.url = "github:alfredricker/penumbra";
    penumbra.inputs.nixpkgs.follows = "nixpkgs";
    # Our shared look: themes, wallpapers (read at runtime) and the Nix side
    # both machines share (keybinds, fonts, icon themes).
    brittfred.url = "github:alfredricker/brittfred-themes";
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
    musnix.url = "github:musnix/musnix";
    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";
    claude-code.url = "github:sadjow/claude-code-nix";
    codex-cli.url = "github:sadjow/codex-cli-nix";
    sandhouse.url = "github:Rotomodo/sandhouse-nix-flake";
    sandhouse.inputs.nixpkgs.follows = "nixpkgs";
    antigravity-nix.url = "github:jacopone/antigravity-nix";
    antigravity-nix.inputs.nixpkgs.follows = "nixpkgs";
    synkopa.url = "github:alfredricker/synkopa-flake";
    synkopa.inputs.nixpkgs.follows = "nixpkgs";
    # PengVIn lives on Radicle (rad:z2K8fticzSEZb5PF9YDFk2GHY3V3b); this is a
    # seed node's plain git mirror of it, so no Radicle node is needed here.
    pengvin.url = "git+https://oak.radicle.garden/z2K8fticzSEZb5PF9YDFk2GHY3V3b.git?ref=main";
    pengvin.inputs.nixpkgs.follows = "nixpkgs";
    lean4-nix.url = "github:lenianiva/lean4-nix";
    lean4-nix.inputs.nixpkgs.follows = "nixpkgs";
    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";
    agenix.inputs.home-manager.follows = "home-manager";
    agenix.inputs.darwin.follows = "";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      stylix,
      niri-flake,
      nix-index-database,
      ...
    }@inputs:
    {
      nixosConfigurations = {
        nixos = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            {
              nixpkgs.overlays = [
                inputs.claude-code.overlays.default
                inputs.codex-cli.overlays.default
                inputs.antigravity-nix.overlays.default
                inputs.synkopa.overlays.default
                (final: prev: {
                  # Upstream's flake has no overlay, and its menu entry only
                  # comes from its own installer, so add both here.
                  pengvin = final.symlinkJoin {
                    inherit (inputs.pengvin.packages.x86_64-linux.pengvin) name meta;
                    paths = [
                      # It only looks for NVIDIA's Vulkan driver in /etc and /usr.
                      (inputs.pengvin.packages.x86_64-linux.pengvin.overrideAttrs (old: {
                        postPatch = (old.postPatch or "") + ''
                          substituteInPlace apps/pengvin/src/run/driver.rs --replace-fail \
                            '"/usr/local/share/vulkan/icd.d"' '"/run/opengl-driver/share/vulkan/icd.d"'
                        '';
                      }))
                      (final.makeDesktopItem {
                        name = "pengvin";
                        desktopName = "PengVIn";
                        exec = "pengvin gui";
                        icon = "pengvin";
                        startupWMClass = "pengvin";
                        categories = [ "Game" ];
                      })
                    ];
                    postBuild = ''
                      for size in 256 512; do
                        install -Dm644 ${inputs.pengvin}/crates/pengvin-gui/assets/icon-$size.png \
                          $out/share/icons/hicolor/''${size}x$size/apps/pengvin.png
                      done
                    '';
                  };
                  # turbo (needed to build modrinth-app) uses `box` patterns, which
                  # rust 1.100 removed; `deref!` is the replacement. Drop this once
                  # nixpkgs' turbo builds again (it fails here if turbo changes).
                  turbo-unwrapped = prev.turbo-unwrapped.overrideAttrs (old: {
                    postPatch = (old.postPatch or "") + ''
                      substituteInPlace crates/turborepo-{cache,lsp}/src/lib.rs \
                        --replace-fail 'feature(box_patterns)' 'feature(deref_patterns)'
                      substituteInPlace crates/turborepo-cache/src/multiplexer.rs --replace-fail \
                        'box turborepo_api_client::Error::CacheDisabled { .. }' \
                        'deref!(turborepo_api_client::Error::CacheDisabled { .. })'
                      substituteInPlace crates/turborepo-lsp/src/lib.rs --replace-fail \
                        'box DaemonError::VersionMismatch(message)' \
                        'deref!(DaemonError::VersionMismatch(message))'
                    '';
                  });
                  # nixpkgs' pname doesn't match the name in the package's own
                  # metadata, which fails the build (needed by beets). Drop this
                  # once nixpkgs renames it.
                  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
                    (pyFinal: pyPrev: {
                      discogs-client = pyPrev.discogs-client.overridePythonAttrs {
                        pname = "python3-discogs-client";
                      };
                    })
                  ];
                })
              ];
            }
            ./system/configuration.nix
            inputs.penumbra.nixosModules.default
            inputs.brittfred.nixosModules.default
            nix-index-database.nixosModules.nix-index
            inputs.sandhouse.nixosModules.default
            { programs.sandhouse.enable = true; }

            # SECRETS
            inputs.agenix.nixosModules.default
            { environment.systemPackages = [ inputs.agenix.packages.x86_64-linux.default ]; }

            # HOME MANAGER
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = { inherit inputs; };
              home-manager.sharedModules = [
                stylix.homeModules.stylix
                niri-flake.homeModules.niri
                inputs.penumbra.homeModules.default
                inputs.brittfred.homeModules.default
                inputs.nixvim.homeModules.nixvim
              ];
              home-manager.users.fred = ./home/home.nix;
            }
          ];
        };
      };
    };
}
