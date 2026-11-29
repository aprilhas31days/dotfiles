#!/bin/bash
BLOCKS=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")

check_active() {
    local ac
    ac=$(cat /sys/class/power_supply/ADP1/online 2>/dev/null)
    [ "$ac" != "1" ] && return 1
    local status
    status=$(playerctl status 2>/dev/null)
    [ "$status" != "Playing" ] && return 1
    return 0
}

cava -p ~/.config/cava/waybar.ini | while IFS=';' read -r -a values; do
    if ! check_active; then
        echo ""
        continue
    fi
    result=""
    for v in "${values[@]}"; do
        v="${v//[^0-9]/}"
        [ -n "$v" ] && result+="${BLOCKS[$v]}"
    done
    echo "$result"
done
