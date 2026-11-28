#!/usr/bin/env bash

# Only one lock screen, ever. flock is atomic: if two lock requests arrive at the
# same moment (e.g. hypridle + a keybind), the second one exits right here.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/lock.sh.lock"
flock -n 9 || exit 0
# hyprlock already running from somewhere else (not via this script)
pidof hyprlock >/dev/null && exit 0

SHADER="$HOME/.config/hypr/shaders/crt-glitch.frag"

# Unset shader (empty string) after unlock
restore() { hyprctl eval 'hl.config({ decoration = { screen_shader = "" } })'; }
trap restore EXIT

# hyprctl eval "hl.config({ decoration = { screen_shader = \"$SHADER\" } })"
hyprlock
