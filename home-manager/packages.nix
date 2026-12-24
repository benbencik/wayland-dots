{ pkgs, ... }:

{
  # User-specific packages
  # System-wide packages should go in /etc/nixos/configuration.nix
  home.packages = with pkgs; [
    # Development
    gh # github cli tool
    claude-code
    github-copilot-cli
    nodejs
    pnpm
    python3
    conda
    gcc
    libclang
    gnumake
    autoconf
    pkg-config

    # Debugging & Profiling
    lldb
    valgrind
    perf
    samply

    # Nix
    devenv
    nixfmt
    nix-du

    # CLI Tools
    vim # also in nixos/; without this one, .txt/.md/.py files open in LibreOffice
    eza
    tree
    ripgrep # better grep
    jq
    wget
    unzip
    tldr

    # System Monitoring
    htop
    bottom # nice rust-based top
    lsof
    linuxPackages.cpupower
    sampler # terminal dashboard from shell commands (sampler/config.yml, grid tile); patched, see overlays.nix
    # conky # replaced by the sampler tile (sampler/config.yml)

    # Files
    yazi
    thunar # file manager
    xfconf # thunar: saves its preferences
    tumbler # thunar: image/video thumbnails
    ncdu # terminal disk space analyzer
    libimobiledevice # some iphone thing
    ifuse # some iphone thing

    # Desktop (Hyprland/Wayland)
    hyprpolkitagent
    hyprsunset
    grim
    slurp
    wl-clipboard
    cliphist # clipboard manager
    pywalfox-native # `pywalfox update`: Firefox follows `theme <name>`
    sound-theme-freedesktop # timer chime (mako/config on-notify)

    # Audio, Bluetooth, Wifi
    wiremix
    pamixer
    playerctl
    bluetuith
    wifitui

    # Encryption & VPN
    nym
    gocryptfs
    pinentry-all

    # Browsers & Communication
    chromium
    tor-browser
    signal-desktop

    # Documents & Writing
    obsidian
    libreoffice
    pandoc
    typst
    typstyle
    texliveFull
    # inkscape # needed for latex svg package

    # Media
    yt-dlp
    termusic
    obs-studio
    gimp

    # Time Tracking
    watson
    porsmo
  ];
}
