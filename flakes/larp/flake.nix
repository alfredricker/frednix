{
  description = "LarpCity (larp) Xbox Series compatibility layer, packaged from the upstream Linux/Proton release";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        larp = pkgs.callPackage ./package.nix { };
        default = larp;
      };

      apps.${system}.default = {
        type = "app";
        program = "${self.packages.${system}.larp}/bin/larp";
      };

      overlays.default = final: prev: {
        larp = final.callPackage ./package.nix { };
      };
    };
}
