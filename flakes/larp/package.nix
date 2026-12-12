# `larp` on Linux, running skuza's VODKA engine.
#
# VODKA (github.com/skuza-oss/vodka) is a faster fork of LarpCity (larp), an
# Xbox Series -> Windows D3D12 compatibility layer. Upstream VODKA is
# Windows-only, but it keeps larp's Wine / vkd3d-proton code paths; only the
# linux/ launcher scripts were dropped. So this package takes:
#
#   from the larp Linux release: linux/ scripts (umu-run + Proton), bin/ with
#     the MSVC runtime DLLs, DLSS, FSR and the Agility SDK (unused under
#     vkd3d-proton);
#   from the VODKA Windows release: vodka.exe (installed as bin/larp.exe, so
#     the scripts and the prefix's per-exe "Windows 11" key keep working) and
#     its shader-replace/ set.
#
# Not supported by VODKA upstream. The WebView2 GUI launcher is left out: use
# the CLI plus env vars / ~/.config/larp/linux.env. VODKA-only runtimes
# (Streamline, MFG-Unlocker) come from a PowerShell script and are not fetched.
#
# State: Proton prefix, saves and DLSS dir are shared with LarpCity in
# ~/.local/share/larp; the shader/pipeline cache goes to ~/.cache/vodka (not
# ~/.cache/larp) so VODKA does not reuse caches LarpCity's translator built.
# You supply your own game files. Proton (Experimental or GE-Proton 11-16+)
# comes from Steam.
#
#   larp-setup              one time: Proton prefix + d3dcompiler_47
#   larp /path/to/game.exe  launch (add `--console series-s` for <=12 GB VRAM)
#
# To bump either side: change its version, set its hash = "", rebuild, paste
# the hash it prints.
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
  larpVersion = "1.3.0";
  vodkaVersion = "0.6.1";

  larpSrc = fetchurl {
    url = "https://github.com/larpcity/larp/releases/download/v${larpVersion}/larp-v${larpVersion}-linux-linux-FULL.zip";
    hash = "sha256-QtWxHS6G5TH3ZHDhRJvSGUTnLmWn7MnzgRLGc7ELE/0=";
  };

  vodkaSrc = fetchurl {
    url = "https://github.com/skuza-oss/vodka/releases/download/v${vodkaVersion}/vodka-win64.zip";
    hash = "sha256-yK2f6Qk4tq1tNLRzEkLIKnhPkzai9a7xwQC7ICC2nsQ=";
  };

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
stdenvNoCC.mkDerivation {
  pname = "larp-vodka";
  version = "${vodkaVersion}+larp${larpVersion}";

  srcs = [
    larpSrc
    vodkaSrc
  ];

  nativeBuildInputs = [
    unzip
    makeWrapper
  ];

  # The VODKA zip has no top-level folder; give it one so both unpack cleanly.
  unpackPhase = ''
    runHook preUnpack
    unzip -q ${larpSrc}
    mkdir vodka
    unzip -q ${vodkaSrc} -d vodka
    runHook postUnpack
  '';

  sourceRoot = "Larp";
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/larp $out/bin
    cp -r . $out/share/larp

    # Swap LarpCity's engine for VODKA's.
    install -m644 ../vodka/vodka.exe $out/share/larp/bin/larp.exe
    rm -rf $out/share/larp/bin/shader-replace
    cp -r ../vodka/shader-replace $out/share/larp/bin/shader-replace
    mkdir -p $out/share/larp/vodka
    cp -r ../vodka/{README.md,CHANGELOG.md,LICENSE,licenses} $out/share/larp/vodka/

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
        --set-default LARP_NO_NIX_AUTO 1 \
        --run 'export LARP_LINUX_CACHE="''${LARP_LINUX_CACHE:-''${XDG_CACHE_HOME:-$HOME/.cache}/vodka}"'
    done
    ln -s larp-run $out/bin/larp

    runHook postInstall
  '';

  meta = {
    description = "Xbox Series to Windows D3D12 compatibility layer: VODKA engine with LarpCity's Linux/Proton launcher";
    homepage = "https://github.com/skuza-oss/vodka";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "larp";
  };
}
