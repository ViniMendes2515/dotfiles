#!/bin/bash

STATUS=$(playerctl status 2>/dev/null)

if [ -z "$STATUS" ] || [ "$STATUS" = "No players found" ]; then
    exit 0
fi

PLAYER=$(playerctl metadata --format '{{playerName}}' 2>/dev/null)
TITLE=$(playerctl metadata title 2>/dev/null)
ARTIST=$(playerctl metadata artist 2>/dev/null)

case "$PLAYER" in
    spotify)  ICON="󰓇" ;;
    firefox)  ICON="󰗃" ;;
    chromium) ICON="󰗃" ;;
    chrome)   ICON="󰗃" ;;
    *)        ICON="♪" ;;
esac

if [ "$STATUS" = "Paused" ]; then
    ICON="$ICON ⏸"
fi

if [ -n "$ARTIST" ]; then
    echo "$ICON  $TITLE - $ARTIST"
else
    echo "$ICON  $TITLE"
fi
