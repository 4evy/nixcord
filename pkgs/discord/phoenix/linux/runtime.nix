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
