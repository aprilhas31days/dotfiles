#!/bin/bash
CLASS="net.venipa.ytmdesktop"
WIN_W=480
WIN_H=680
X=$(( (1920 - WIN_W) / 2 ))
Y=50

if hyprctl clients -j | python3 -c "import json,sys; exit(0 if any(c['class']=='$CLASS' for c in json.load(sys.stdin)) else 1)" 2>/dev/null; then
    hyprctl dispatch focuswindow "class:$CLASS"
else
    youtube-music-for-desktop &
    sleep 2
fi

hyprctl dispatch setfloating "class:$CLASS"
hyprctl dispatch resizewindowpixel "exact $WIN_W $WIN_H,class:$CLASS"
hyprctl dispatch movewindowpixel "exact $X $Y,class:$CLASS"
