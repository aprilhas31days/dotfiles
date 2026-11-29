#!/bin/bash

VIDEO="$HOME/wallpapers/hypnotic-eyes-moewalls-com.mp4"
STATIC="$HOME/.config/hypr/eyes-static.png"
AC_PATH="/sys/class/power_supply/ADP1/online"

is_charging() {
    [ "$(cat "$AC_PATH" 2>/dev/null)" = "1" ]
}

start_video() {
    mpvpaper -o 'no-audio loop panscan=1.0' '*' "$VIDEO" &
    sleep 1
    pkill -x awww-daemon 2>/dev/null
}

start_static() {
    awww-daemon --no-cache 2>/dev/null &
    sleep 0.5
    awww img "$STATIC" --transition-type fade --transition-duration 1
    sleep 0.5
    pkill -x mpvpaper 2>/dev/null
}

# Initial state
if is_charging; then
    start_video
else
    start_static
fi

# Monitor for changes
PREV=$(cat "$AC_PATH" 2>/dev/null)
while true; do
    sleep 4
    CURR=$(cat "$AC_PATH" 2>/dev/null)
    if [ "$CURR" != "$PREV" ]; then
        PREV="$CURR"
        if [ "$CURR" = "1" ]; then
            start_video
        else
            start_static
        fi
    fi
done
