{ withSunbird }:
pkgs:
let
  runtime = import ../../linux-runtime.nix pkgs;
in
with pkgs;
{
  inherit (runtime) driverEnv;
  linked = runtime.linked ++ [ systemdLibs ];
  dlopen = runtime.dlopen ++ [
    glib # The standalone video probe opens GLib and GObject
    # Phoenix opens libgstva and libgstapp by name during video playback
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-base
    gst_all_1.gstreamer
    # Unlike Electron, CEF chooses the GTK version at runtime
    gtk3
    gtk4
    speechd-minimal
    vulkan-loader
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
  ]
  ++ lib.lists.optionals withSunbird [
    # Sunbird invokes these helpers by name, including inside the FHS namespace
    glib.bin # gdbus
    libnotify
    libsecret
    wl-clipboard
    xclip
  ];
}
