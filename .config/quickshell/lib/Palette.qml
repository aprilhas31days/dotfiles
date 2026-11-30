pragma Singleton
import Quickshell
import QtQuick

Singleton {
    // ── Surfaces ─────────────────────────────────────────
    readonly property color void_:     "#0a0610"   // base surface
    readonly property color raised:    "#1e0f22"   // cards, popups
    readonly property color line:      "#2a1f30"   // quiet borders, unfocused frame

    // ── Accent ───────────────────────────────────────────
    readonly property color crimson:      "#d6486a"  // fills, borders, icons, focus frame
    readonly property color crimsonText:  "#db6786"  // crimson used as text (lighter tint)
    readonly property color violet:    "#9b6fbd"   // secondary, workspaces with windows
    readonly property color red:       "#ff5a3c"   // errors and critical only
    readonly property color sage:      "#7a9e7e"   // success, charging
    readonly property color amber:     "#c4a46a"   // warning

    // ── Text ─────────────────────────────────────────────
    readonly property color bright:    "#ede5f5"   // titles
    readonly property color secondary: "#c8b8d8"   // body text
    readonly property color muted:     "#9486a3"   // hints, timestamps

    // ── Border opacity helpers ────────────────────────────
    // calm  = 25% crimson (bar islands, resting popups)
    // mid   = 40% crimson (media, OSD, launcher, password)
    // loud  = 2px solid crimson (notifications)
    readonly property color borderCalm: Qt.rgba(0.839, 0.282, 0.416, 0.25)
    readonly property color borderMid:  Qt.rgba(0.839, 0.282, 0.416, 0.40)

    // ── Shared geometry ──────────────────────────────────
    readonly property int   radius:    14
    readonly property int   radiusSm:  10
    readonly property string font:     "JetBrains Mono"
}
