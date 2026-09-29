#!/usr/bin/env bash

THEME_FILE="$HOME/.config/theming/current-theme.conf"

# Read one color from the theme file (exact key match)
color() { awk -v k="$1" '$1 == k { print $2; exit }' "$THEME_FILE"; }

foreground=$(color foreground)
background=$(color background)
selection_foreground=$(color selection_foreground)
selection_background=$(color selection_background)
border_color=$(color active_border_color)
dim=$(color color8)     # grey, for non-selected items
accent=$(color color2)  # green, prompt block + scrollbar
yellow=$(color color11) # typed filter text
orange=$(color color3)  # multi-selected items

# Default: app launcher. With --dmenu: plain bemenu reading items from stdin
cmd=bemenu-run

if [ "$1" = "--dmenu" ]; then
    cmd=bemenu
    shift
fi

# Launch Bemenu with the extracted colors
#   title  = prompt block      filter = typed text      normal/alt = other items
#   hb/hf  = current item      sb/sf  = multi-selected  scb/scf    = scrollbar
"$cmd" "$@" \
    -P "❯" \
    --tb "$accent" \
    --tf "$background" \
    --fb "$background" \
    --ff "$yellow" \
    --cb "$foreground" \
    --cf "$background" \
    --nb "$background" \
    --nf "$dim" \
    --ab "$background" \
    --af "$dim" \
    --hb "$selection_background" \
    --hf "$selection_foreground" \
    --sb "$background" \
    --sf "$orange" \
    --fbb "$background" \
    --fbf "$yellow" \
    --scb "$background" \
    --scf "$accent" \
    --bdr "$border_color"
