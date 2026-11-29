#!/bin/bash
CLASS="$1"
CMD="$2"

if hyprctl clients -j | jq -e ".[] | select(.class == \"$CLASS\")" > /dev/null 2>&1; then
    hyprctl dispatch focuswindow "class:$CLASS"
else
    exec "$CMD"
fi
