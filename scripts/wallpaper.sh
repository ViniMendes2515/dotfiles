#!/bin/bash

WALLPAPER_DIR="$HOME/Wallpapers"
PORTRAIT_DIR="$HOME/Wallpapers/portrait"
PRIMARY="DP-2"
SECONDARY="HDMI-A-1"

wofi_pick() {
    local dir="$1"
    local prompt="$2"
    find "$dir" -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.gif" \) \
        | sort \
        | awk '{print "img:"$0}' \
        | wofi -c ~/.config/wofi/wallpaper -s ~/.config/wofi/style-wallpaper.css --show dmenu --prompt "$prompt" -n
}

main() {
    # Pick landscape wallpaper for primary monitor
    choice=$(wofi_pick "$WALLPAPER_DIR" "Primary ($PRIMARY):")
    [ -z "$choice" ] && exit 0
    primary_wall=$(echo "$choice" | sed 's/^img://')

    # Pick portrait wallpaper for secondary monitor (Esc to skip)
    choice2=$(wofi_pick "$PORTRAIT_DIR" "Portrait ($SECONDARY):")
    secondary_wall=$(echo "$choice2" | sed 's/^img://')

    # Apply per monitor
    awww img "$primary_wall" -o "$PRIMARY" --transition-type any --transition-fps 60 --transition-duration .5
    if [ -n "$secondary_wall" ]; then
        awww img "$secondary_wall" -o "$SECONDARY" --transition-type any --transition-fps 60 --transition-duration .5
    fi

    # Extract colors from primary
    wal -i "$primary_wall" -n

    # Reload apps
    swaync-client --reload-css
    cat ~/.cache/wal/colors-kitty.conf > ~/.config/kitty/current-theme.conf

    # Reload waybar to pick up new colors
    pkill waybar; sleep 0.5; waybar &
}

main
