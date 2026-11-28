#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <wallpaper-number>" >&2
    exit 1
fi

wallpaper_number="$1"
wallpaper_dir="$HOME/.config/wallpapers"

wallpaper_path=""
for ext in png jpg jpeg webp; do
    if [[ -f "$wallpaper_dir/$wallpaper_number.$ext" ]]; then
        wallpaper_path="$wallpaper_dir/$wallpaper_number.$ext"
        break
    fi
done

if [[ -z "$wallpaper_path" ]]; then
    echo "Wallpaper not found: $wallpaper_dir/$wallpaper_number.{png,jpg,jpeg,webp}" >&2
    exit 1
fi

mapfile -t monitors < <(hyprctl monitors | awk '/^Monitor / {print $2}')

if [[ ${#monitors[@]} -eq 0 ]]; then
    echo "No monitors detected by hyprctl monitors" >&2
    exit 1
fi

for monitor in "${monitors[@]}"; do
    hyprctl hyprpaper wallpaper "$monitor,$wallpaper_path"
done
