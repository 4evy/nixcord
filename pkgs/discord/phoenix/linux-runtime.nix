pkgs: with pkgs; {
  linked = [
    alsa-lib
    at-spi2-core
    cairo
    cups.lib
    dbus.lib
    expat
    glib
    libgbm
    libpulseaudio
    libx11
    libxcb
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
    gst_all_1.gstreamer
    gtk3
    krb5.lib
    libglvnd
    libva
    libxcursor
    pciutils
    pipewire
    speechd-minimal
    vulkan-loader
    wayland
  ];
  gstPlugins = with gst_all_1; [
    gst-plugins-base
    gst-plugins-good
    gst-plugins-bad
    gst-libav
  ];
  tools = [
    pciutils
    xdg-utils
    zenity
  ];
}
