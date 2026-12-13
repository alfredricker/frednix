{
  description = "Synkopa DAW (packaged from the upstream .deb release)";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  # The latest upstream release's metadata. `nix flake update` refetches it, so the
  # package follows new releases with no manual bump: version and .deb URL/sha256
  # (GitHub's asset digest) are read from this JSON in package.nix.
  inputs.synkopa-release = {
    url = "file+https://api.github.com/repos/miskibin/synkopa/releases/latest";
    flake = false;
  };

  outputs =
    { self, nixpkgs, synkopa-release }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      release = builtins.fromJSON (builtins.readFile synkopa-release);
    in
    {
      packages.${system} = rec {
        synkopa = pkgs.callPackage ./package.nix { inherit release; };
        default = synkopa;
      };

      apps.${system}.default = {
        type = "app";
        program = "${self.packages.${system}.synkopa}/bin/synkopa-app";
      };

      overlays.default = final: prev: {
        synkopa = final.callPackage ./package.nix { inherit release; };
      };
    };
}
