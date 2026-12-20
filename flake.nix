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
    vodka.url = "path:./flakes/vodka";
    vodka.inputs.nixpkgs.follows = "nixpkgs";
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
                inputs.vodka.overlays.default
                (final: prev: {
                  # Work around poetry 2.4.1 test failures on python 3.14 in
                  # nixos-unstable (test_executor.py assertion mismatches).
                  poetry = prev.poetry.overridePythonAttrs (old: {
                    disabledTests = (old.disabledTests or [ ]) ++ [
                      "test_execute_executes_a_batch_of_operations"
                      "test_execute_prints_warning_for_yanked_package"
                    ];
                  });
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
