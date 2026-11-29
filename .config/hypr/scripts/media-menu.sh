#!/bin/bash
choice=$(printf "⏸  Play / Pause\n⏭  Next\n⏮  Previous\n⏩  +10s\n⏪  -10s" | rofi -dmenu -p "$(playerctl metadata --format '{{title}} — {{artist}}')" -i)

case "$choice" in
    "⏸  Play / Pause") playerctl play-pause ;;
    "⏭  Next")         playerctl next ;;
    "⏮  Previous")     playerctl previous ;;
    "⏩  +10s")         playerctl position 10+ ;;
    "⏪  -10s")         playerctl position 10- ;;
esac
