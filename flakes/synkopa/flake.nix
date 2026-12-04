{
  description = "Synkopa DAW (packaged from the upstream .deb release)";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        synkopa = pkgs.callPackage ./package.nix { };
        default = synkopa;
      };

      apps.${system}.default = {
        type = "app";
        program = "${self.packages.${system}.synkopa}/bin/synkopa-app";
      };

      overlays.default = final: prev: {
        synkopa = final.callPackage ./package.nix { };
      };
    };
}
