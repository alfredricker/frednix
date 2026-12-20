# VODKA (github.com/skuza-oss/vodka): Xbox Series -> Windows D3D12
# compatibility layer, run on Linux through umu-launcher + Proton.
#
# Built from VODKA's own Linux release, which carries its linux/ scripts (based
# on LarpCity's), vodka.exe and shader-replace/. The native Tauri GUI
# (vodka-launcher) is left out: use the CLI plus env vars /
# ~/.config/vodka/linux.env.
#
# The scripts need Microsoft's x64 d3dcompiler_47.dll with one exact SHA-256.
# Upstream's `setup.sh --install-compiler` downloads it beside vodka.exe, which
# is read-only here, so the same Windows SDK cabinet is fetched at build time,
# checked against the same hashes, and installed beside vodka.exe.
#
# State (VODKA's defaults): saves ~/.local/share/vodka/data, Proton prefix
# ~/.local/share/vodka/proton, shader/pipeline cache ~/.cache/vodka. You supply
# your own game files. Proton (GE-Proton 11-16+ or Experimental) comes from
# Steam; set PROTONPATH to pick one.
#
#   vodka-setup                    check files, prefix and Proton
#   vodka --prepare full /game     translate shaders up front (optional)
#   vodka /path/to/game            play (add `-- --console series-s` for <=12 GB VRAM)
#
# To bump: change vodkaVersion, set its hash = "", rebuild, paste the hash.
{
  lib,
  stdenvNoCC,
  fetchurl,
  cabextract,
  bash,
  umu-launcher,
  coreutils,
  gnugrep,
}:

let
  vodkaVersion = "0.8.1";

  src = fetchurl {
    url = "https://github.com/skuza-oss/vodka/releases/download/v${vodkaVersion}/vodka-linux-x86_64.tar.gz";
    hash = "sha256-0CV8M3y4JsTeSC6/U1h63Vs3HAVxD7+XS/etKjgobkg=";
  };

  # Windows SDK cabinet and member that linux/setup.sh uses.
  compilerCab = fetchurl {
    url = "https://download.microsoft.com/download/38ab8f6d-3676-4860-ae84-3361308b9d7f/KIT_BUNDLE_WINDOWSSDK_MEDIACREATION/Installers/61d57a7a82309cd161a854a6f4619e52.cab";
    hash = "sha256-2VHx7vwFFkPtKKC6i+6AQJe7nW5+4wnVwb4E+CcsBIY=";
  };
  compilerMember = "fil3585cb2ea5db13cc0838f8d06b5c9679";
  compilerSha256 = "3e56c1a0867aa04cbca948b3664fcac5d51275865cd044a45a3fd6ce636ee914";

  runtimePath = lib.makeBinPath [
    umu-launcher
    coreutils
    gnugrep
  ];
in
stdenvNoCC.mkDerivation {
  pname = "vodka";
  version = vodkaVersion;
  inherit src;

  nativeBuildInputs = [ cabextract ];

  sourceRoot = "vodka";
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    share=$out/share/vodka
    mkdir -p $share $out/bin
    cp -r vodka.exe shader-replace linux README.md CHANGELOG.md LICENSE licenses $share/

    cabextract -q -L -F ${compilerMember} -d compiler ${compilerCab}
    echo "${compilerSha256}  compiler/${compilerMember}" | sha256sum -c -
    install -m644 compiler/${compilerMember} $share/d3dcompiler_47.dll

    for cmd in vodka:run.sh vodka-setup:setup.sh; do
      substitute ${./launch.sh} $out/bin/''${cmd%%:*} \
        --subst-var-by bash ${bash}/bin/bash \
        --subst-var-by runtimePath ${runtimePath} \
        --subst-var-by share $share \
        --subst-var-by script ''${cmd#*:}
      chmod +x $out/bin/''${cmd%%:*}
    done

    runHook postInstall
  '';

  meta = {
    description = "Xbox Series to Windows D3D12 compatibility layer, run through Proton";
    homepage = "https://github.com/skuza-oss/vodka";
    # VODKA is GPL-3.0+; the bundled d3dcompiler_47.dll is Microsoft's.
    license = [
      lib.licenses.gpl3Plus
      lib.licenses.unfree
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "vodka";
  };
}
