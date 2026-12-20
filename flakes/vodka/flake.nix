{
  description = "VODKA on Linux: Xbox Series to D3D12 compatibility layer via umu-launcher + Proton";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      # The bundled d3dcompiler_47.dll is unfree.
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      packages.${system} = rec {
        vodka = pkgs.callPackage ./package.nix { };
        default = vodka;
      };

      apps.${system}.default = {
        type = "app";
        program = "${self.packages.${system}.vodka}/bin/vodka";
      };

      overlays.default = final: prev: {
        vodka = final.callPackage ./package.nix { };
      };
    };
}
