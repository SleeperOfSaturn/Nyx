#packages/packages.nix

pkgs: with pkgs; [
    # Editors and development
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    neovim
    vscodium
    git
    gh
    gcc
    gnumake
    binutils
    cmake
    ninja
    pkg-config
    gdb

    # Languages
    python3
    swift
    swiftpm
    vala

    # Engines and simulation
    godot

    # Shell and terminal
    pay-respects
    btop
    fastfetch

    # Command-line utilities
    wget
    curl
    aria2
    jq
    unzip
    openssl
    appimage-run

    # Security and keys
    gnupg
    seahorse
    howdy

    # Disks and storage
    ntfs3g
    baobab

    # Desktop (Pantheon and Wayland)
    pantheon-tweaks
    mako
    waybar
    fuzzel
    grim
    slurp
    wl-clipboard

    # Hardware
    surface-control

    # Phones and devices
    usbmuxd
    libimobiledevice
    libusbmuxd
    libplist

    # Applications
    nicotine-plus
    gimp
    tsukimi
    (callPackage ./mdex.nix {})

    # Games and education
    heroic
    prismlauncher
    supertux
    tuxpaint
    tuxtype

    # partition management
    dosfstools
    gparted
    parted

    # syd
    flatpak-builder
    whatweb
    ghauri
    httpx
    subfinder
    bind
    socat
    nmap
    ideviceinstaller
    p7zip
    qemu
    usbutils
    nushell
    evolution
    wezterm
    ghostty
    drumgizmo
    lsp-plugins
    surge-xt
    ardour
    altserver-linux
    iloader
    ventoy
    gparted
    pfetch
    master.xtool
    uv
    stdenv.cc.cc.lib
    ffmpeg
    chromaprint
]
