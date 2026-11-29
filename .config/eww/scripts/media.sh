#!/bin/bash
# Outputs JSON for the media widget

STATUS=$(playerctl status 2>/dev/null)
if [ "$STATUS" = "" ] || [ "$STATUS" = "No players found" ]; then
    echo '{"status":"stopped","title":"","artist":"","art":"","position":0,"length":1}'
    exit
fi

TITLE=$(playerctl metadata xesam:title 2>/dev/null)
ARTIST=$(playerctl metadata xesam:artist 2>/dev/null)
ART=$(playerctl metadata mpris:artUrl 2>/dev/null)
POSITION=$(playerctl position 2>/dev/null | awk '{printf "%d", $1}')
LENGTH=$(playerctl metadata mpris:length 2>/dev/null | awk '{printf "%d", $1/1000000}')

# Download art to a temp file if it's a URL
if [[ "$ART" == http* ]]; then
    CACHE="/tmp/eww-media-art.jpg"
    curl -s -o "$CACHE" "$ART" 2>/dev/null
    ART="$CACHE"
fi

TITLE=$(echo "$TITLE" | sed 's/"/\\"/g')
ARTIST=$(echo "$ARTIST" | sed 's/"/\\"/g')

echo "{\"status\":\"$STATUS\",\"title\":\"$TITLE\",\"artist\":\"$ARTIST\",\"art\":\"$ART\",\"position\":${POSITION:-0},\"length\":${LENGTH:-1}}"
