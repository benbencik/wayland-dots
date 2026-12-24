{ pkgs, ... }:

{
  # User-specific packages
  # System-wide packages should go in /etc/nixos/configuration.nix
  home.packages = with pkgs; [
    # Development Tools
    nodejs
    python3
    conda
    gcc
    gnumake
    libclang
    autoconf
    valgrind
    lldb
    pkg-config
    devenv
    pnpm
    perf
    samply

    # CLI Tools
    time
    htop
    tree
    wget
    vim
    jq
    lsof
    eza
    fzf
    tldr
    wifitui
    ripgrep # better grep
    bottom # nice rust-based top
    sampler # terminal dashboard from shell commands (sampler/config.yml, grid tile); patched, see overlays.nix
    gh # github cli tool
    bluetuith
    nix-du
    nixfmt

    gocryptfs
    pinentry-all

    # Shell
    starship

    # Media & Productivity
    yt-dlp
    termusic
    obs-studio
    gimp

    # File Management
    yazi
    pcmanfm
    ncdu # terminal disk space analyzer

    # Wayland Tools
    grim
    slurp
    wl-clipboard
    # conky # replaced by the sampler tile (sampler/config.yml)
    hypridle

    # Audio
    playerctl
    wiremix
    pamixer

    # Browsers
    chromium
    tor-browser

    # Communication
    signal-desktop

    # Documents & Writing
    obsidian
    libreoffice
    pandoc
    typst
    typstyle

    # Time Tracking
    watson
    porsmo

    # Other
    linuxPackages.cpupower
    github-copilot-cli
    claude-code
    unzip
    nym
    texliveFull
    # inkscape # needed for latex svg package
    cliphist # clipboard manager
    hyprpolkitagent
    hyprsunset
    sound-theme-freedesktop # timer chime (mako/config on-notify)
    pywalfox-native # `pywalfox update`: Firefox follows `theme <name>`
    thunar # file manager
    xfconf # thunar: saves its preferences
    tumbler # thunar: image/video thumbnails
    libimobiledevice # some iphone thing
    ifuse # some iphone thing
  ];
}
