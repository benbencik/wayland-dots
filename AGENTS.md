# wayland-dots

Personal NixOS + Hyprland desktop config for one laptop. See `README.md` for layout and install.

## Ask before editing `nixos/`

`nixos/` is the live system config: boot, login, users, firewall, VPN. Editing it is fine, but show the
change and get a yes first. A mistake here can break boot or login, and edits can go live without a manual
rebuild: `system.autoUpgrade` builds whatever is on disk monthly, as root, committed or not.

After an edit, check that it evaluates:
`nixos-rebuild dry-build -I nixos-config=$PWD/nixos/configuration.nix`

Leave `nixos-rebuild switch` to the user.

## Everything else

Scripts, themes, waybar, `hypr/` and so on are low stakes: just edit. They are symlinked into `~/.config`,
so changes apply immediately. `home-manager/` changes need `home-manager switch`.

## Everywhere

This repo is public: no passwords, keys, tokens or other private data.
