{ pkgs, ... }:

# Windows VST3 plugins bridged into native Linux hosts (Synkopa etc.) via yabridge.
#
# Bridged plugins live in their own prefix, separate from FL Studio's:
# yabridge is built against a pinned Wine (9.21 staging) and the FL prefix
# runs Wine 11, and a prefix shouldn't be opened by an older Wine than the
# one that created it.
#
# Install a plugin:
#   plugin-wine wine ~/Downloads/SomePluginSetup.exe
#   yabridgectl sync
# The bridged copies land in ~/.vst3/yabridge, which is on VST3_PATH.
# `yabridgectl status` shows what's bridged.
let
  wine = pkgs.wineWow64Packages.yabridge;

  plugin-wine = pkgs.writeShellScriptBin "plugin-wine" ''
    export WINEPREFIX="''${PLUGIN_WINEPREFIX:-$HOME/.local/share/wineprefixes/yabridge}"
    export WINEARCH=win64
    export WINEDEBUG="''${WINEDEBUG:--all}"
    export PATH="${wine}/bin:${pkgs.winetricks}/bin:$PATH"
    if [ $# -eq 0 ]; then
      echo "usage: plugin-wine <command> [args...]   (e.g. plugin-wine winecfg)" >&2
      exit 1
    fi
    if [ ! -f "$WINEPREFIX/system.reg" ]; then
      echo "Creating wine prefix at $WINEPREFIX ..."
      mkdir -p "$WINEPREFIX"
      wineboot --init
      wineserver --wait
    fi
    exec "$@"
  '';
in
{
  home.packages = [
    pkgs.yabridge
    pkgs.yabridgectl
    plugin-wine
  ];
}
