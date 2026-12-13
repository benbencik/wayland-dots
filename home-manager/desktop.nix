{ pkgs, ... }:

{
  home.sessionVariables = {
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
