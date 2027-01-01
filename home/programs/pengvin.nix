{ pkgs, inputs, ... }:

# PengVIn (flake input from Radicle, see flake.nix). Launch from the menu or
# run `pengvin gui`.
#
# Upstream's menu entry only comes from its own installer, so add one here.
let
  upstream = inputs.pengvin.packages.${pkgs.stdenv.hostPlatform.system}.pengvin;

  patched = upstream.overrideAttrs (old: {
    # TEMPORARY: nixpkgs' cargo-setup-hook sets AWS_LC_SYS_USE_SYSTEM=1, so
    # aws-lc-sys needs a system AWS-LC, which upstream's flake doesn't provide
    # (as of 0.3.3). Drop this once upstream adds aws-lc to its buildInputs.
    buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.aws-lc ];

    # It only looks for NVIDIA's Vulkan driver in /etc and /usr.
    postPatch = (old.postPatch or "") + ''
      substituteInPlace apps/pengvin/src/run/driver.rs --replace-fail \
        '"/usr/local/share/vulkan/icd.d"' '"/run/opengl-driver/share/vulkan/icd.d"'
    '';
  });

  desktopItem = pkgs.makeDesktopItem {
    name = "pengvin";
    desktopName = "PengVIn";
    exec = "pengvin gui";
    icon = "pengvin";
    startupWMClass = "pengvin";
    categories = [ "Game" ];
  };

  pengvin = pkgs.symlinkJoin {
    inherit (upstream) name meta;
    paths = [
      patched
      desktopItem
    ];
    postBuild = ''
      for size in 256 512; do
        install -Dm644 ${inputs.pengvin}/crates/pengvin-gui/assets/icon-$size.png \
          $out/share/icons/hicolor/''${size}x$size/apps/pengvin.png
      done
    '';
  };
in
{
  home.packages = [ pengvin ];
}
