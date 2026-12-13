{ ... }:

{
  imports = [
    ./overlays.nix # patched / overridden packages
    ./packages.nix # home.packages
    ./dotfiles.nix # live links into this repo, pywalfox, theme bootstrap
    ./shell.nix # zsh, starship, fzf, bat, zoxide, direnv, git
    ./desktop.nix # kitty, GTK, cursor
  ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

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

  # Let Home Manager install and manage itself
  programs.home-manager.enable = true;
}
