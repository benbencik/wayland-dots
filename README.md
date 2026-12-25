# wayland-dots

Hyprland desktop on NixOS. The configs live in this repo and Home Manager links them into `~/.config`.

This is my personal config for one laptop, so some of it won't be relevant to you. Fork it and make your
own version: [What to change](#what-to-change) lists the parts specific to me or my machine.

![Obsidian next to two terminal](screenshots/20261225_12h43m38s_grim.png)

![Workspace 8: 2x2 terminal grid](screenshots/20261225_12h43m43s_grim.png)

## What's used

| Part | Program |
|---|---|
| Window manager | Hyprland (Lua config, `hypr/hyprland.lua`) |
| Bar | waybar. Right-click `bt` opens the bluetooth menu (devices, stop/start, restart) |
| Notifications, volume/brightness popup | mako, `scripts/osd.sh` |
| Launcher, menus | bemenu, in theme colors via `scripts/bemenu-color-run.sh` |
| Lock, idle | hyprlock, hypridle (`hypr/hypridle.conf`; lock keys run `loginctl lock-session`) |
| Wallpaper, night light | hyprpaper, hyprsunset |
| Terminal, shell | kitty, zsh + oh-my-zsh, starship, fzf, zoxide, bat, eza |
| Clipboard history | cliphist |
| Bluetooth, wifi, audio | bluetuith, wifitui, wiremix (terminal UIs) |
| Dashboard | sampler (`sampler/config.yml`) |
| Time tracking | watson |

Workspace 8 opens at login as four kitty windows tiled 2x2: bluetuith, wiremix, hello-duck, sampler
(`start_grid` in `hypr/hyprland.lua`).

## Layout

| Folder | Contents |
|---|---|
| `nixos/` | system config: boot, services, users, Hyprland, fonts (`nym.nix`: NymVPN daemon) |
| `home-manager/home.nix` | packages, program settings, the `~/.config` links |
| `hypr/` | Hyprland, hyprlock, hypridle, hyprpaper, hyprsunset, the workspace 8 kitty session |
| `waybar/`, `mako/`, `sampler/` | configs for those programs |
| `scripts/` | helper scripts, linked as `~/.config/scripts` |
| `theming/` | theme switcher and themes |

## What to change

**Before the first install:**

| What | Where |
|---|---|
| Username (`benb`) | `nixos/configuration.nix`: `trusted-users`, `users.users.benb` (twice) and its `description`; `home-manager/home.nix`: `home.username`, `home.homeDirectory` |
| Git name and email | `home-manager/shell.nix`: `programs.git` |
| Time zone, locale | `nixos/configuration.nix`: `time.timeZone` (Prague), `i18n.extraLocaleSettings` (Czech formats) |
| Keyboard layout | `hypr/hyprland.lua`: `kb_layout`, `kb_variant` (US + Slovak, `Alt+Shift` switches) |
| VPN | I use NymVPN, see [below](#vpn) if you don't |
| State version | `system.stateVersion` and `home.stateVersion`: on a new install, use the release you installed (it's in the `/etc/nixos/configuration.nix` the installer wrote) |

`grep -rn "benb\|bencik" nixos home-manager` finds every place with my name.

**Depends on your hardware:**

| What | Where |
|---|---|
| Swap | `zramSwap.memoryPercent` in `nixos/configuration.nix`: compressed swap in RAM, 25% of my 32 GB. With less RAM go higher (the NixOS default is 50). Swap on disk belongs in `hardware-configuration.nix` |
| Monitors | `hl.monitor` lines in `hypr/hyprland.lua`: my docks and screens. Keep only the last one (`output = ""`), which handles any monitor, then add your own |
| Battery | Named `BAT0` here; check yours with `ls /sys/class/power_supply`. Used in `services.tlp` (charges to 80%, only on laptops that support limits), `waybar/config`, `sampler/config.yml` and the `tlp-*` aliases in `home-manager/shell.nix` |
| Boot entries | `configurationLimit = 2` in `nixos/configuration.nix`, because my `/boot` is only 100 MB. Raise it if yours is bigger, to have more versions to roll back to |
| Driver fixes | `boot.kernelModules` (USB-C) and `boot.kernelParams` (Bluetooth) in `nixos/configuration.nix`: added for this laptop, try without them |

**Personal taste:**

- `home-manager/packages.nix`: my apps. `texliveFull` alone is about 6 GB.
- Autostart in `hypr/hyprland.lua`: Firefox, Obsidian, Signal and the workspace 8 grid.
- `sampler/config.yml`: the dashboard shows what I care about (Nix store, VPN, battery, watson).
- `hypr/hyprsunset.conf`: night light from 20:00 to 7:00.

### VPN

`nixos/nym.nix` is only for NymVPN. It installs the daemon and also adjusts the firewall for it, so don't
keep it if you use another VPN or none. To remove it:

1. Delete `./nym.nix` from `imports` in `nixos/configuration.nix`.
2. Delete `nym` from `home-manager/packages.nix` and the `nym-status` alias from `home-manager/shell.nix`.
3. Delete the `vpn`, `entry` and `exit` lines from `sampler/config.yml`, or point them at your VPN.

## Install

Start from a normal NixOS install. The installer writes `/etc/nixos/hardware-configuration.nix` (disks,
CPU), which `nixos/configuration.nix` imports from there because it differs per machine. If it's missing,
run `sudo nixos-generate-config` or fill in `nixos/hardware-configuration.example.nix`.

If you're not me, make the edits in [What to change](#what-to-change) after step 1, before building anything.

1. Clone anywhere (`nix-shell -p git` if git is missing) and enter the repo:
   ```bash
   git clone https://github.com/benbencik/wayland-dots <dir> && cd <dir>
   ```
2. System, once per machine:
   ```bash
   sudo nix-channel --add https://channels.nixos.org/nixos-unstable nixos
   sudo nix-channel --update
   sudo nixos-rebuild switch -I nixos-config=$PWD/nixos/configuration.nix
   sudo passwd <username>   # only if the installer didn't create this user
   ```
   The config records its own location, so afterwards plain `sudo nixos-rebuild switch` works from
   anywhere. If you move the repo, run the `-I` command once more.
3. Install Home Manager (channel tracking master):
   ```bash
   nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager
   nix-channel --update
   nix-shell '<home-manager>' -A install
   home-manager switch -f $PWD/home-manager/home.nix   # first run; afterwards plain `home-manager switch`
   ```
4. Copy `wallpapers/` by hand. It's not in git; files are named `0`–`9` (`.png`, `.jpg`, `.jpeg` or `.webp`).
5. Reboot and log into Hyprland.

`home.nix` finds the repo by its own location, so there's no link script. Everything else refers to
files through `~/.config/...`, never the repo path. The links point straight at the repo, so config edits
apply immediately; only package changes need `home-manager switch`.

## Manual steps

- **Firefox:** enable the Pywalfox add-on and click "Fetch Pywal colors" in its settings (once). After
  that `theme <name>` recolors Firefox live.
- **Obsidian:** Settings → Appearance → Themes "Default", then enable the CSS snippet "theme". To use the
  custom theme, copy it into the Obsidian folder and change its `manifest.json`.

## Keys

`SUPER` plus:

| Key | Action |
|---|---|
| `Return` | kitty |
| `D` | app launcher |
| `SHIFT+V` | clipboard history |
| `Q` / `F` | close / fullscreen |
| `W`, then `0`–`9` | wallpaper |
| `R` | resize mode |
| `0` | power menu: `l` lock, `s` suspend, `r` reboot, `e` logout, `shift+s` poweroff |
| `SHIFT+R` | reload Hyprland and waybar |
| `Print` / `SHIFT+Print` | screenshot of the screen / an area, to the clipboard |

Without `SUPER`, `Print` / `SHIFT+Print` save the screenshot to `~/Pictures` instead.

## Theming

A theme is a plain kitty theme file in `theming/themes/`. `theming/main.sh` (alias `theme`) turns it into
one color file per program in `theming/generated/` (git-ignored), so switching themes never touches
committed configs. The first `home-manager switch` generates the default theme.

```bash
kitten themes                                  # browse themes, note the name
theme add "Gruvbox Material Dark Medium"       # save it to theming/themes/ and apply
theme gruvbox-material                         # switch
theme                                          # list (* = active)
```

Configs use color roles (`bg fg accent subtle info secondary warn urgent highlight muted`), mapped from
the theme in `theming/main.sh`. A theme can override a role with a `<role> #hex` line.

