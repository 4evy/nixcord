pkgs: with pkgs; {
  # Linked by both Electron and Phoenix's CEF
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
    stdenv.cc.cc.lib
  ];

  # Also needed by helpers and shared objects without a direct dependency
  dlopen = [
    curl.out # Crashpad
    fontconfig
    gdk-pixbuf
    krb5.lib # HTTP Negotiate
    libglvnd
    libpulseaudio
    libva
    libxcb # SwiftShader loads XCB independently of Chromium
    libxcursor
    pciutils # libpci.so.3, not lspci
    pipewire
    wayland
  ];

  # On non-NixOS hosts, distro drivers may depend on libraries outside the
  # Nix closure. Keep explicit driver selections and non-Mesa VA drivers
  driverEnv = ''
    if [[ ! -v VK_DRIVER_FILES && ! -v VK_ICD_FILENAMES && ! -v VK_ADD_DRIVER_FILES ]]; then
      if [[ -d ${addDriverRunpath.driverLink}/share/vulkan/icd.d ]]; then
        # The bundled Vulkan loader doesn't know NixOS's driver directory
        export VK_ADD_DRIVER_FILES=${addDriverRunpath.driverLink}/share/vulkan/icd.d
      else
        export VK_DRIVER_FILES=${mesa}/share/vulkan/icd.d
        if [[ ! -v VK_IMPLICIT_LAYER_PATH && ! -v VK_ADD_IMPLICIT_LAYER_PATH ]]; then
          export VK_ADD_IMPLICIT_LAYER_PATH=${mesa}/share/vulkan/implicit_layer.d
        fi
      fi
    fi
    if [[ ! -d ${addDriverRunpath.driverLink}/share/glvnd/egl_vendor.d &&
          ! -v __EGL_VENDOR_LIBRARY_DIRS && ! -v __EGL_VENDOR_LIBRARY_FILENAMES ]]; then
      export __EGL_VENDOR_LIBRARY_DIRS=${mesa}/share/glvnd/egl_vendor.d
    fi
    if [[ ! -d ${addDriverRunpath.driverLink}/lib/gbm && ! -v GBM_BACKENDS_PATH ]]; then
      export GBM_BACKENDS_PATH=${mesa}/lib/gbm
    fi
    if [[ ! -d ${addDriverRunpath.driverLink}/lib/dri && ! -v LIBVA_DRIVERS_PATH ]]; then
      export LIBVA_DRIVERS_PATH=${mesa}/lib/dri:/usr/lib/dri:/usr/lib64/dri:/usr/lib/${stdenvNoCC.hostPlatform.parsed.cpu.name}-linux-gnu/dri
    fi
  '';
}
