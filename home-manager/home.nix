{ config, pkgs, lib, ... }:

let
  # Repo root = the folder above this file, wherever the repo is cloned.
  # Works because the `home-manager` command realpath's home.nix before evaluating it
  # (plain Nix would NOT follow the ~/.config/home-manager symlink).
  dotsDir = toString ./..;
in
{
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Patched packages (each .patch is a plain diff against the nixpkgs source, applied after its own patches)
  nixpkgs.overlays = [
    (final: prev: {
      # sampler v1.1.0 (unmaintained) hardcodes 256-color grey/gradients; the patch makes it follow
      # the kitty theme (status bar in color8, sparklines use the config's `gradient`) and draws
      # sparklines from 0 with 1/8-cell tops, so an idle graph is empty.
      sampler = prev.sampler.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./sampler.patch ];
      });
    })
  ];

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "benb";
  home.homeDirectory = "/home/benb";
  home.enableNixpkgsReleaseCheck = false;

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "23.11"; # Please read the comment before changing.

  # User-specific packages
  # System-wide packages should go in /etc/nixos/configuration.nix
  home.packages = with pkgs; [
    # Development Tools
    nodejs
    python3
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
    sampler # terminal dashboard from shell commands (sampler/config.yml, grid tile); patched, see nixpkgs.overlays
    gh # github cli tool
    bluetuith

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
    wallust
    # conky # replaced by the sampler tile (sampler/config.yml)
    hypridle
    
    # Audio
    playerctl
    wiremix
    pamixer
    
    # Browsers
    brave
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
    pywalfox-native # `pywalfox update`: Firefox follows `theme <name>`
    thunar # file manager
    xfconf # thunar: saves its preferences
    tumbler # thunar: image/video thumbnails
    libimobiledevice # some iphone thing
    ifuse # some iphone thing
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  # Guard: if dotsDir ever resolved to ~/.config (home.nix evaluated through the symlink),
  # every link below would point at itself. Fail the build instead.
  assertions = [{
    assertion = builtins.readFileType "${dotsDir}/home-manager" == "directory";
    message = "dotsDir = ${dotsDir} is not the repo. Run through the `home-manager` command.";
  }];

  # Live links into this repo (out-of-store: edits apply instantly, no rebuild needed).
  # New machine: home-manager switch -f <repo>/home-manager/home.nix
  home.file = let
    link = path: config.lib.file.mkOutOfStoreSymlink "${dotsDir}/${path}";
  in {
    ".config/hypr".source = link "hypr";
    ".config/waybar".source = link "waybar";
    ".config/mako".source = link "mako";
    # ".config/conky".source = link "conky";
    ".config/sampler".source = link "sampler";
    ".config/scripts".source = link "scripts";
    ".config/theming".source = link "theming";
    ".config/wallpapers".source = link "wallpapers";
    ".config/starship.toml".source = link "starship.toml";
    ".config/home-manager".source = link "home-manager"; # where `home-manager switch` finds this file

    # Firefox colors via the Pywalfox add-on: it reads ~/.cache/wal/colors.json through this native
    # helper. Declared here (not `pywalfox install`) so the path never points at an old store path.
    ".mozilla/native-messaging-hosts/pywalfox.json".text = builtins.toJSON {
      name = "pywalfox";
      description = "Automatically theme your browser using the colors generated by Pywal";
      path = "${pkgs.writeShellScript "pywalfox-host" "exec ${pkgs.pywalfox-native}/bin/pywalfox start"}";
      type = "stdio";
      allowed_extensions = [ "pywalfox@frewacom.org" ];
    };
  };
  xdg.cacheFile."wal/colors.json".source = config.lib.file.mkOutOfStoreSymlink "${dotsDir}/theming/generated/pywal.json";

  # Fresh clone: generate theming/generated/ (kitty, waybar, mako, hyprlock include files from it)
  home.activation.theme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [ ! -e "${dotsDir}/theming/generated/name" ]; then
      run ${pkgs.bash}/bin/bash "${dotsDir}/theming/main.sh" gruvbox-material
    fi
  '';

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/benb/etc/profile.d/hm-session-vars.sh
  #

  home.sessionVariables = {
    EDITOR = "vim";
    GTK_THEME = "Everforest-Dark-Medium";
  };

  # Cursor: installs the theme, sets XCURSOR_THEME/SIZE and the GTK cursor
  # (Hyprland's HYPRCURSOR_* + XCURSOR_* are also set in hypr/hyprland.lua)
  home.pointerCursor = {
    enable = true;
    name = "everforest-cursors-light";
    package = pkgs.everforest-cursors;
    size = 25;
    gtk.enable = true;
  };

  # Let Home Manager install and manage itself
  programs.home-manager.enable = true;

  # ============================================
  # Terminal
  # ============================================

  programs.kitty = {
    enable = true;
    # Colors follow the theming system (`theme <name>`, see theming/main.sh)
    extraConfig = "include ~/.config/theming/generated/kitty.conf";
    settings = {
      editor = "vim";
      confirm_os_window_close = 0;
      # Fira Code Nerd Font
      # Hack Nerd Font
      font_family = "IosevkaTerm Nerd Font";
      font_size = "12.0";
      remember_window_size = "no"; # else kitty reopens maximized if last one closed that way

      # Tabs: slanted powerline tabs at the top
      tab_bar_edge = "top";
      tab_bar_style = "powerline";
      tab_powerline_style = "slanted";
      tab_title_template = "{index}: {title}";

      scrollback_lines = 10000;
    };
  };

  # ============================================
  # Development Tools
  # ============================================

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
    config = {
      whitelist = {
        prefix = ["~/Code"];
      };
    };
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultOptions = [ "--color=16" ]; # only the 16 terminal colors -> follows the theme via kitty
  };

  programs.bat = {
    enable = true;
    config.theme = "ansi"; # terminal colors -> follows the theme via kitty
  };

  # Smarter cd: `z <part of path>` jumps to frequent dirs, `zi` picks with fzf
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    historySubstringSearch.enable = true; # type part of a command, Up/Down cycles matches

    initContent = ''
      # Re-trigger direnv when VSCode opens a terminal in a direnv-managed folder
      if [[ -f .envrc ]]; then
        eval "$(direnv export zsh)"
      fi

      # Sort completions by last modified (newest first)
      zstyle ':completion:*' file-sort modification

      # Tea timer: tea 180 | tea 3m | tea 2m30s (default 2m). Survives closing the terminal.
      # List: systemctl --user list-timers   Cancel: systemctl --user stop tea.timer
      tea() {
        systemd-run --user -q --unit=tea --collect --on-active="''${1:-120}" --timer-property=AccuracySec=1s \
          notify-send -u critical "🍵 Tea timer"
      }
    '';

    oh-my-zsh = {
      enable = true;
      # theme = "spaceship";
      # custom = "${pkgs.spaceship-prompt}/share/zsh";
      plugins = [ "git" ];
    };

    history = {
      size = 10000;
      path = "$HOME/.zsh_history";
    };

    shellAliases = {
      # CLI replacements
      ls = "eza";
      ll = "eza -l";
      la = "eza -la";
      ptn = "python";
      
      # NixOS management
      nix-conf = "sudo nano /etc/nixos/configuration.nix";
      nix-update = "sudo nixos-rebuild switch";
      nix-search = "nix search nixpkgs";
      hm-update = "home-manager switch";
      
      # Watson time tracking
      ws = "watson stop";
      we = "watson edit";
      wa = "watson aggregate | tail";
      wr = "watson restart";
      
      # Power management
      tlp-notebook = "sudo tlp fullcharge BAT0";
      tlp-desktop = "sudo tlp setcharge 30 80 BAT0";
      
      # Custom scripts
      duck = "~/.config/scripts/hello-duck.sh";
      nym-status = "~/.config/scripts/nym-status.py";
      theme = "~/.config/theming/main.sh"; # theme | theme <name> | theme add "<kitten theme>"
    };

  };

  # ============================================
  # Version Control
  # ============================================

  programs.git = {
    enable = true;
    settings = {
      user.name = "benbencik";
      user.email = "bencik42@gmail.com";
      pull.rebase = true;
      color.ui = "auto";
      init.defaultBranch = "main";
    };
  };

  # ============================================
  # GTK Theme
  # ============================================

  gtk = {
    enable = true;
    theme = {
      name = "Everforest-Dark-Medium";
      # nixpkgs builds only the default colorscheme; upstream's "medium" tweak gives *-Medium
      package = pkgs.everforest-gtk-theme.overrideAttrs (old: {
        installPhase = builtins.replaceStrings [ "--theme all" ] [ "--tweaks medium" ] old.installPhase;
      });
    };
    iconTheme = {
      name = "Gruvbox-Plus-Dark";
      package = pkgs.gruvbox-plus-icons;
    };
    gtk4.theme = null;
  };
}
