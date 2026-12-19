{ pkgs, ... }:

# Splice desktop app (Windows, Electron) under Wine, used to download samples and
# presets. There is no Linux build. It runs from the Nix store: Splice publishes a
# portable Windows zip next to its MSIX installer (which Wine can't install).
#
# Launch "Splice" from the launcher (Mod+Space) or run `splice`. `splice-wine winecfg` etc. for the prefix.
# To update: bump `version` in spliceApp, set hash = "", rebuild, paste the new hash.
# (Current version: https://desktop.splice.com/conveyor/stable/metadata.properties)
#
# Every Wine prefix links Documents to ~/Documents, so downloads land on the
# Linux side where native apps and the other prefixes see them:
#   samples                -> ~/Documents/Splice
#   Serum (2) presets      -> ~/Documents/Xfer/Serum 2 Presets/Presets/Splice
#                             (seen by Serum 2 in the yabridge prefix)
let
  wine = pkgs.wineWow64Packages.stagingFull;

  spliceApp = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "splice-desktop-windows";
    version = "5.4.15";
    src = pkgs.fetchurl {
      url = "https://desktop.splice.com/conveyor/stable/splice-${finalAttrs.version}-windows-amd64.zip";
      hash = "sha256-fwz7W2JZpHDD6ZYAgsVRTW+wdceFr/CWneEgu98KHps=";
    };
    nativeBuildInputs = [ pkgs.unzip ];
    dontUnpack = true;
    dontFixup = true; # Windows binaries: nothing to patch
    installPhase = ''
      mkdir -p $out/share/splice
      unzip -q $src -d $out/share/splice
    '';
    meta = {
      description = "Splice desktop app, Windows build (run under Wine)";
      homepage = "https://splice.com";
      license = pkgs.lib.licenses.unfree;
      sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
    };
  });

  env = ''
    export WINEPREFIX="''${SPLICE_WINEPREFIX:-$HOME/.local/share/wineprefixes/splice}"
    export WINEARCH=win64
    export WINEDEBUG="''${WINEDEBUG:--all}"
    export PATH="${wine}/bin:${pkgs.winetricks}/bin:$PATH"

    ensure_prefix() {
      if [ ! -f "$WINEPREFIX/system.reg" ]; then
        echo "Creating wine prefix at $WINEPREFIX ..."
        mkdir -p "$WINEPREFIX"
        wineboot --init
        wineserver --wait
      fi
      # One-time prefix settings; bump the marker's number when adding one.
      #  - Splice finds Serum 2's preset folder through the key Serum 2's installer
      #    writes; Serum itself lives in the yabridge prefix, so set it here too.
      #  - Without an X11 tray (niri has none) Wine draws Splice's tray icon in a
      #    standalone always-on-top window; turn that window off.
      marker="$WINEPREFIX/.prefix-setup-v2"
      if [ ! -f "$marker" ]; then
        wine reg add 'HKLM\Software\Wow6432Node\XferRecords\Serum2InstallerPrefs' \
          /v PresetsDir /t REG_SZ /d 'C:\users\'"$USER"'\Documents\Xfer\Serum 2 Presets' /f >/dev/null \
          && wine reg add 'HKCU\Software\Wine\Explorer' /v ShowSystray /t REG_DWORD /d 0 /f >/dev/null \
          && touch "$marker"
        wineserver --wait
      fi
    }
  '';

  splice-wine = pkgs.writeShellScriptBin "splice-wine" ''
    ${env}
    if [ $# -eq 0 ]; then
      echo "usage: splice-wine <command> [args...]   (e.g. splice-wine winecfg)" >&2
      exit 1
    fi
    ensure_prefix
    exec "$@"
  '';

  splice = pkgs.writeShellScriptBin "splice" ''
    ${env}
    ensure_prefix
    cd ${spliceApp}/share/splice
    # Chromium's GPU process crashes under Wine here and falls back to software anyway.
    exec wine Splice.exe --disable-gpu "$@"
  '';
in
{
  home.packages = [
    splice
    splice-wine
  ];

  xdg.desktopEntries.splice = {
    name = "Splice";
    genericName = "Sample and Preset Library";
    exec = "splice %u";
    icon = "audio-x-generic";
    terminal = false;
    categories = [
      "AudioVideo"
      "Audio"
    ];
    # "Open in Splice" links and the sign-in callback from the browser.
    mimeType = [ "x-scheme-handler/splice" ];
  };
}
