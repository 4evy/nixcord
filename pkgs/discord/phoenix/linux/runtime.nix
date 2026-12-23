pkgs: with pkgs; {
  linked = [
    alsa-lib
    at-spi2-core
    cairo
    cups.lib
    dbus.lib
    expat
    libgbm
    libx11
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    nspr
    nss
    pango
    systemdLibs
  ];
  # Loaded at runtime by the host, media process and CEF helpers
  dlopen = [
    curl.out
    fontconfig
    gdk-pixbuf
    glib # The standalone video probe opens GLib and GObject
    # Phoenix opens libgstva and libgstapp by name during video playback
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-base
    gst_all_1.gstreamer
    gtk3
    krb5.lib
    libglvnd
    # Also linked by the media engine, but CEF loads it by name
    libpulseaudio
    libva
    libxcb # The host opens XCB independently of CEF
    libxcursor
    pciutils # CEF loads libpci.so.3, not the lspci command
    pipewire
    speechd-minimal
    vulkan-loader
    wayland
  ];
  # The host checks these names on disk independently of the dynamic linker
  probed = {
    "libnss3.so" = nss;
    "libnspr4.so" = nspr;
    "libatk-bridge-2.0.so.0" = at-spi2-core;
    "libcups.so.2" = cups.lib;
    "libgbm.so.1" = libgbm;
    "libgstreamer-1.0.so.0" = gst_all_1.gstreamer;
    "libgstapp-1.0.so.0" = gst_all_1.gst-plugins-base;
    "libva.so.2" = libva;
    "libva-drm.so.2" = libva;
    "libpipewire-0.3.so.0" = pipewire;
    "libEGL.so.1" = libglvnd;
  };
  gioModules = [ glib-networking ];
  gstPlugins = with gst_all_1; [
    gst-plugins-good
    gst-libav
  ];
  tools = [
    xdg-utils
    zenity
  ];
}
