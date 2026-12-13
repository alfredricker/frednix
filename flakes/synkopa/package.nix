# Synkopa DAW, repackaged from the upstream Linux .deb release.
# Building from source would need ONNX Runtime, the sample library and the
# pnpm/Tauri toolchain fetched at build time, so the prebuilt bundle is used.
#
# Version and source come from `release` (GitHub's latest-release JSON, a flake input),
# so `nix flake update` picks up new releases. If one adds a library the bundle needs,
# the build fails in autoPatchelf naming it: add it to buildInputs below.
{
  release,
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  makeShellWrapper,
  alsa-lib,
  cairo,
  dbus,
  gdk-pixbuf,
  glib,
  gst_all_1,
  gtk3,
  libsoup_3,
  webkitgtk_4_1,
  lilv,
  pipewire,
  libx11,
  libxi,
  libappindicator-gtk3,
  vulkan-loader,
}:

let
  version = lib.removePrefix "v" release.tag_name;
  deb = lib.findFirst (a: a.name == "Synkopa_${version}_amd64.deb")
    (throw "synkopa: release ${release.tag_name} has no Synkopa_${version}_amd64.deb")
    release.assets;
in
stdenv.mkDerivation {
  pname = "synkopa";
  inherit version;

  src = fetchurl {
    url = deb.browser_download_url;
    sha256 = lib.removePrefix "sha256:" deb.digest;
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
    makeShellWrapper
  ];

  buildInputs = [
    alsa-lib
    cairo
    dbus
    gdk-pixbuf
    glib
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gtk3
    libsoup_3
    stdenv.cc.cc.lib
    webkitgtk_4_1
    vulkan-loader # sketchpad/ace-synth-gpu (0.9.5x+)
  ];

  # Loaded with dlopen at runtime, so autoPatchelf can't see them:
  # lilv for LV2 hosting, PipeWire's libjack for the JACK backend,
  # X11/Xi for plugin editor windows.
  runtimeDependencies = [
    lilv
    pipewire.jack
    libx11
    libxi
    libappindicator-gtk3
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x $src .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r usr/* $out/

    # Tauri resolves its resource dir as <exe>/../lib/<productName>, so the real
    # binary stays in bin/. The bundled ONNX Runtime is dlopened from lib/Synkopa/ort.
    mv $out/bin/wave-app $out/bin/.wave-app-unwrapped

    substituteInPlace $out/share/applications/Synkopa.desktop \
      --replace-fail "Exec=wave-app" "Exec=synkopa-app %f" \
      --replace-fail "Categories=" "Categories=AudioVideo;Audio;Midi;"

    runHook postInstall
  '';

  # Wrapped by hand: the GUI needs a shell wrapper (see below), and the CLI gets its own.
  dontWrapGApps = true;

  # Command names follow upstream: `synkopa` is the CLI (its docs, scripts and MCP setup
  # call it that) and the window is the app (here `synkopa-app`, upstream's `wave-app`).
  #
  # On every start the app writes a `synkopa` CLI launcher into ~/.local/bin pointing at
  # its own store path; that shadows the profile and goes stale after updates. WAVE_CLI_DIR
  # moves it to a cache dir put on PATH for the app's children only, so the app still sees it.
  # No WEBKIT_* renderer variables here: Synkopa picks the WebKitGTK renderer itself at
  # startup (shared-memory compositing + synchronous overflow scrolling on 2.52+, see
  # app/src/plugin_loop.rs) and treats any such variable as a user override that skips it.
  postFixup = ''
    # --argv0: GTK takes the window class (niri's app-id) from argv[0]; without it the
    # window reports ".wave-app-unwrapped". Synkopa finds itself via /proc/self/exe.
    makeShellWrapper $out/bin/.wave-app-unwrapped $out/bin/synkopa-app \
      "''${gappsWrapperArgs[@]}" \
      --argv0 synkopa \
      --run 'export WAVE_CLI_DIR="''${XDG_CACHE_HOME:-$HOME/.cache}/synkopa/cli"; export PATH="$WAVE_CLI_DIR:$PATH"'
    ln -s synkopa-app $out/bin/wave-app

    makeShellWrapper $out/bin/.wave-app-unwrapped $out/bin/synkopa --add-flags --cli
  '';

  meta = {
    description = "Open-source DAW with an FL Studio-style pattern workflow";
    homepage = "https://github.com/miskibin/synkopa";
    license = lib.licenses.agpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "synkopa-app";
  };
}
