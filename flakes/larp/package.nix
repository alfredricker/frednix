# LarpCity (larp): Xbox Series → Windows D3D12 compatibility layer, run under
# Proton via umu-run. Packaged from the upstream Linux release zip, which ships
# a prebuilt larp.exe plus the linux/ launcher scripts (building from source
# needs a Rust MSVC cross toolchain, cargo-xwin and dxc).
#
# The package is read-only; larp keeps its Proton prefix, saves, settings and
# shader caches in ~/.local/share/larp and ~/.cache/larp (override in
# ~/.config/larp/linux.env, see share/larp/linux/config.example.env).
# You supply your own game files. Proton (Experimental or GE-Proton 11-16+)
# comes from Steam.
#
#   larp-setup              one time: Proton prefix + d3dcompiler_47
#   larp /path/to/game.exe  launch (add `--console series-s` for <=12 GB VRAM)
#
# To bump: change `version`, set `hash = ""`, rebuild, paste the hash it prints.
{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  makeWrapper,
  bashInteractive,
  umu-launcher,
  winetricks,
  wineWow64Packages,
  cabextract,
  curl,
  coreutils,
  findutils,
  gawk,
  gnugrep,
  gnused,
  procps,
  xset,
}:

let
  runtimePath = lib.makeBinPath [
    umu-launcher
    winetricks
    cabextract
    curl
    coreutils
    findutils
    gawk
    gnugrep
    gnused
    procps
    xset
  ];
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "larp";
  version = "1.3.0";

  src = fetchurl {
    url = "https://github.com/larpcity/larp/releases/download/v${finalAttrs.version}/larp-v${finalAttrs.version}-linux-linux-FULL.zip";
    hash = "sha256-QtWxHS6G5TH3ZHDhRJvSGUTnLmWn7MnzgRLGc7ELE/0=";
  };

  nativeBuildInputs = [
    unzip
    makeWrapper
  ];

  sourceRoot = "Larp";
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/larp $out/bin
    cp -r . $out/share/larp
    chmod +x $out/share/larp/linux/*.sh
    # The scripts use `compgen`, which only bashInteractive has.
    sed -i '1s|^#!.*bash.*$|#!${bashInteractive}/bin/bash|' \
      $out/share/larp/linux/*.sh $out/share/larp/linux/tests/*.sh

    # LARP_NO_NIX_AUTO: the scripts otherwise try to `nix develop` a source
    # checkout when a tool is missing; everything they need is on PATH here.
    # wine is a suffix fallback for winetricks (Proton's own wine runs the game).
    for cmd in run setup; do
      makeWrapper $out/share/larp/linux/$cmd.sh $out/bin/larp-$cmd \
        --prefix PATH : ${runtimePath} \
        --suffix PATH : ${lib.makeBinPath [ wineWow64Packages.stagingFull ]} \
        --set-default LARP_NO_NIX_AUTO 1
    done
    ln -s larp-run $out/bin/larp

    runHook postInstall
  '';

  meta = {
    description = "LarpCity: Xbox Series to Windows D3D12 compatibility layer, launched via Proton";
    homepage = "https://github.com/larpcity/larp";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "larp";
  };
})
