#!/usr/bin/env bash

# Color roles ($bg $fg $accent $secondary $highlight $muted ...) from theming/main.sh
source "$HOME/.config/theming/generated/colors.sh"

# Default: app launcher. With --dmenu: plain bemenu reading items from stdin
cmd=bemenu-run

if [ "$1" = "--dmenu" ]; then
    cmd=bemenu
    shift
fi

# title  = prompt block      filter = typed text      normal/alt = other items
# hb/hf  = current item (selected: accent background, bg text)
# sb/sf  = multi-selected    scb/scf = scrollbar      fbb/fbf = feedback
"$cmd" "$@" \
    -P "❯" \
    --tb "$accent" \
    --tf "$bg" \
    --fb "$bg" \
    --ff "$highlight" \
    --cb "$fg" \
    --cf "$bg" \
    --nb "$bg" \
    --nf "$muted" \
    --ab "$bg" \
    --af "$muted" \
    --hb "$accent" \
    --hf "$bg" \
    --sb "$bg" \
    --sf "$secondary" \
    --fbb "$bg" \
    --fbf "$highlight" \
    --scb "$bg" \
    --scf "$accent" \
    --bdr "$accent"
