# Synkopa DAW, repackaged from the upstream Linux .deb release.
# Building from source would need ONNX Runtime, the sample library and the
# pnpm/Tauri toolchain fetched at build time, so the prebuilt bundle is used.
#
# To bump: change `version`, set `hash = ""`, rebuild, paste the hash it prints.
{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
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
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "synkopa";
  version = "0.9.46";

  src = fetchurl {
    url = "https://github.com/miskibin/synkopa/releases/download/v${finalAttrs.version}/Synkopa_${finalAttrs.version}_amd64.deb";
    hash = "sha256-L02LAxZqPBwFQZWKwdHgTb92+44YspKJoZTqpvIh0ZI=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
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

    # Tauri resolves its resource dir as <exe>/../lib/<productName>; keep that layout.
    # The bundled ONNX Runtime is dlopened from $out/lib/Synkopa/ort.
    mv $out/bin/wave-app $out/bin/synkopa
    ln -s synkopa $out/bin/wave-app

    substituteInPlace $out/share/applications/Synkopa.desktop \
      --replace-fail "Exec=wave-app" "Exec=synkopa" \
      --replace-fail "Categories=" "Categories=AudioVideo;Audio;Midi;"

    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      # WebKitGTK's DMA-BUF renderer shows a blank window on some GPU/Wayland setups.
      --set-default WEBKIT_DISABLE_DMABUF_RENDERER 1
    )
  '';

  meta = {
    description = "Open-source DAW with an FL Studio-style pattern workflow";
    homepage = "https://github.com/miskibin/synkopa";
    license = lib.licenses.agpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "synkopa";
  };
})
