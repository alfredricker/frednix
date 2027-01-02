{ pkgs, lib, ... }:

# Bright Data CLI (`brightdata` / `bdata`), not in nixpkgs.
# To update: bump version, set both hashes to lib.fakeHash, rebuild, and paste
# in the hashes Nix reports.
let
  pnpm = pkgs.pnpm_10;

  brightdata-cli = pkgs.stdenv.mkDerivation (finalAttrs: {
    pname = "brightdata-cli";
    version = "0.4.4";

    src = pkgs.fetchFromGitHub {
      owner = "brightdata";
      repo = "cli";
      tag = "v${finalAttrs.version}";
      hash = "sha256-U/eoNkUjF93PIpgEyf2yFEtHG70lzpumgpvRjKvDYrY=";
    };

    pnpmDeps = pkgs.fetchPnpmDeps {
      inherit (finalAttrs) pname version src;
      inherit pnpm;
      fetcherVersion = 3;
      hash = "sha256-4SGqBA5Jd+gig2MbVwJjBXWFdmVlbfExnkcR8oYKfZU=";
    };

    nativeBuildInputs = [
      pkgs.nodejs
      pnpm
      pkgs.pnpmConfigHook
      pkgs.makeWrapper
    ];

    buildPhase = ''
      runHook preBuild
      pnpm build
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      CI=true pnpm prune --prod --ignore-scripts
      mkdir -p $out/lib/brightdata-cli
      cp -r dist node_modules package.json $out/lib/brightdata-cli/
      for bin in brightdata bdata; do
        makeWrapper ${lib.getExe pkgs.nodejs} $out/bin/$bin \
          --add-flags $out/lib/brightdata-cli/dist/index.js
      done
      runHook postInstall
    '';

    meta = {
      description = "Bright Data command-line interface";
      homepage = "https://github.com/brightdata/cli";
      license = lib.licenses.mit;
      mainProgram = "brightdata";
    };
  });
in
{
  home.packages = [ brightdata-cli ];
}
