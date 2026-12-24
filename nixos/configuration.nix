# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, options, ... }:

{
  imports =
    [ # Hardware scan: generated per machine by the installer, so it stays out of the repo.
      /etc/nixos/hardware-configuration.nix
      ./nym.nix
      # ./theme.nix
    ];

  # Tell nixos-rebuild where this file lives, wherever the repo is cloned. Must stay in front of the
  # defaults: they contain nixos-config=/etc/nixos/configuration.nix, and the first match wins.
  nix.nixPath = [ "nixos-config=${toString ./configuration.nix}" ] ++ options.nix.nixPath.default;

  # Uses up to 8GB of your 32GB RAM for compressed swap
  zramSwap.enable = true;
  zramSwap.memoryPercent = 25; 

  nix.settings.trusted-users = [ "root" "benb" ];

  services.pcscd.enable = true;

  # services.flatpak.enable = true;

  # Enable the Docker daemon
  virtualisation.docker.enable = true;
  virtualisation.docker.enableOnBoot = false;
 
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;  # save disk space
  };

  services.power-profiles-daemon.enable = false;  

  services.usbmuxd.enable = true;
  # Required for desktop file managers (GNOME Files, Thunar, etc.) to mount iOS devices
  services.gvfs.enable = true;

  boot.kernelModules = [ "typec" "typec_ucsi" "ucsi_acpi" ];

  #services.fprintd.enable = true;
  #security.pam.services.hyprlock = {
  #  fprintAuth = true;
  #};

  programs.direnv.enable = true;

  nix.extraOptions = ''
        extra-substituters = https://devenv.cachix.org
        extra-trusted-public-keys = devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=
  ''; 
 
  services.logind = {
    settings = {
      Login = {
        HandleLidSwitch = "suspend";
      };
    };
  };

  nix.gc = {
    automatic = true;
    # dates = "weekly";
    # keep the last 5 generations
    options = "--delete-older-than 14d";
  };

  system.autoUpgrade = {
    enable = true;
    allowReboot = false;
    dates = "monthly";
    randomizedDelaySec = "45min";
  };
 
  services.tlp = {
      enable = true;
      settings = {
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
	CPU_MAX_PERF_ON_AC = 100; # Use 100% of CPU on AC

        START_CHARGE_THRESH_BAT0 = 40; # 60 and below it starts to charge
        STOP_CHARGE_THRESH_BAT0 = 80; # 80 and above it stops charging

	CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      };
   };

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    glibc
    gcc.cc.lib
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 2; # change this to 1 if boot partition is full
  boot.kernelParams = [ "btusb.enable_autosuspend=0" ];
  # boot.kernelPackages = pkgs.linuxPackages_6_12;


  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Prague";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "cs_CZ.UTF-8";
    LC_IDENTIFICATION = "cs_CZ.UTF-8";
    LC_MEASUREMENT = "cs_CZ.UTF-8";
    LC_MONETARY = "cs_CZ.UTF-8";
    LC_NAME = "cs_CZ.UTF-8";
    LC_NUMERIC = "cs_CZ.UTF-8";
    LC_PAPER = "cs_CZ.UTF-8";
    LC_TELEPHONE = "cs_CZ.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  #services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true; # keep gnome in case a screw something

  # Login: greetd + tuigreet (lists Hyprland, Hyprland-uwsm and GNOME). Locking stays hyprlock.
  services.greetd = {
    enable = true;
    settings.default_session.command =
        "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --asterisks --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
  };

  # Clean tuigreet screen
  systemd.services.greetd.serviceConfig = {
    StandardError = "journal";   # greetd errors go to the journal, not over the login screen
    TTYReset = true;             # reset + clear the console right before tuigreet draws
    TTYVHangup = true;
    TTYVTDisallocate = true;
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  services.tor = {
    enable = true;
    client.enable = true;

    settings = {
      CircuitBuildTimeout = "180";
      LearnCircuitBuildTimeout = "0"; 
    };
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;

    # no device specific volume control
    # wireplumber.extraConfig = {
    #  "10-bluez" = {
    #    "monitor.bluez.properties" = {
    #      "bluez5.enable-hw-volume" = false;
    #    };
    #  };
    # };

    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        FastConnectable = "true";
        Experimental = "true";
        JustWorksRepairing = "always";
        Privacy = "device";
        # Removed ControllerMode = "le" — too restrictive for HID peripherals
      };
    };
  };

  # some bluetooth fix
  # boot.kernelParams = [ "usbcore.autosuspend=-1" ];
  # boot.kernelPackages = pkgs.linuxPackages_6_12;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.benb = {
    isNormalUser = true;
    description = "ben bencik";
    extraGroups = [ "networkmanager" "wheel" "docker"];
    packages = with pkgs; [
    #  thunderbird
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  programs.hyprland.enable = true;
  programs.hyprlock.enable = true;
 

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
  #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
	git
	waybar
	vscode
	brightnessctl  # brightness management
	pavucontrol
	kitty
	bemenu # dmenu equivalent
	# signal-desktop
	hyprpaper # hyprland wallpaper
	zsh
	home-manager
	pcmanfm # ui file manager
	pulsemixer # pulse audio tui mixer
	dbus
	libnotify
	mako # wayland notifications
	tlp # advanced power management
	easyeffects # equalizer
	lldb
	glibc
	gruvbox-dark-icons-gtk
	docker
	vim
	tor
  ];

  fonts.packages = with pkgs; [
  	nerd-fonts.roboto-mono
	nerd-fonts.noto
	nerd-fonts.hack
	nerd-fonts.fira-code
	nerd-fonts.iosevka-term
	iosevka
	nerd-fonts.caskaydia-mono
	font-awesome
	material-design-icons
  ];

  programs.zsh.enable = true;
  users.users.benb.shell = pkgs.zsh;
  
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  programs.gnupg.agent = {
     enable = true;
     enableSSHSupport = true;
  };

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [ ];
  networking.firewall.allowedUDPPorts = [ ];


  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.05"; # Did you read the comment?

}
