#!/usr/bin/env bash
# Tea timer chime (called by mako/config, category timer), played at VOLUME whatever the current volume is.
# Pauses playing media, sets the volume, chimes, then puts both back. Muted stays silent.

set -uo pipefail # no -e: a failed step must not skip putting things back

VOLUME=80
SOUND="$HOME/.nix-profile/share/sounds/freedesktop/stereo/complete.oga"

[[ $(pamixer --get-mute) == true ]] && exit 0

old=$(pamixer --get-volume)
mapfile -t players < <(playerctl -a status -f '{{status}} {{playerInstance}}' 2>/dev/null | sed -n 's/^Playing //p')

restore() {
	pamixer --allow-boost --set-volume "$old"
	for p in "${players[@]}"; do playerctl -p "$p" play; done
}
trap restore EXIT

for p in "${players[@]}"; do playerctl -p "$p" pause; done
(( ${#players[@]} )) && sleep 0.3 # let the music fall silent before the volume goes up
pamixer --set-volume "$VOLUME"
pw-play "$SOUND"
