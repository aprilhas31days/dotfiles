// Brightness / volume OSD — bottom center, ~1.5s auto-hide
// Triggered by key press; slides up 10px on show.
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import ".."

PanelWindow {
    id: root

    // Called from binds.lua via `qs ipc call` or DBus
    function showBrightness(value) { show("brightness", value) }
    function showVolume(value, muted) { show(muted ? "muted" : "volume", value) }

    WlLayerSurface.layer:   WlLayerSurface.Layer.Overlay
    WlLayerSurface.anchors: WlLayerSurface.Anchors.Bottom
                          | WlLayerSurface.Anchors.HorizontalCenter
    WlLayerSurface.margins.bottom: 32

    width:  260
    height: 52
    color:  "transparent"
    visible: shown

    property bool   shown:   false
    property string kind:    "volume"   // "volume" | "brightness" | "muted"
    property int    value:   50

    // Slide up 10px
    property real slideY: shown ? 0 : 10
    Behavior on slideY { NumberAnimation { duration: shown ? 200 : 150; easing.type: shown ? Easing.OutCubic : Easing.InCubic } }

    // Auto-hide after 1.5s, extended while held
    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: root.shown = false
    }

    function show(k, v) {
        kind  = k
        value = Math.max(0, Math.min(100, v))
        shown = true
        hideTimer.restart()
    }

    Rectangle {
        anchors.fill: parent
        transform:    Translate { y: root.slideY }
        radius:       Palette.radius
        color:        Palette.raised
        border.color: Palette.borderMid
        border.width: 1

        RowLayout {
            anchors { fill: parent; margins: 16 }
            spacing: 12

            Image {
                source: {
                    if (root.kind === "muted")       return "image://icon/audio-volume-muted-symbolic"
                    if (root.kind === "brightness") {
                        if (root.value < 30)         return "image://icon/display-brightness-low-symbolic"
                        if (root.value < 70)         return "image://icon/display-brightness-medium-symbolic"
                        return "image://icon/display-brightness-high-symbolic"
                    }
                    if (root.value === 0)             return "image://icon/audio-volume-muted-symbolic"
                    if (root.value < 40)              return "image://icon/audio-volume-low-symbolic"
                    if (root.value < 80)              return "image://icon/audio-volume-medium-symbolic"
                    return "image://icon/audio-volume-high-symbolic"
                }
                sourceSize: Qt.size(20, 20)
                fillMode:   Image.PreserveAspectFit
                // grey out when muted
                opacity: root.kind === "muted" ? 0.4 : 1.0
            }

            Rectangle {
                Layout.fillWidth: true
                height: 6; radius: 3
                color: Palette.void_

                Rectangle {
                    width:  parent.width * (root.kind === "muted" ? 0.6 : root.value / 100)
                    height: parent.height
                    radius: parent.radius
                    color:  root.kind === "muted" ? Palette.line : Palette.crimson
                    Behavior on width { NumberAnimation { duration: 80 } }
                }
            }

            Text {
                text:  root.kind === "muted" ? "muted" : root.value + "%"
                color: root.kind === "muted" ? Palette.muted : Palette.bright
                font { family: Palette.font; pixelSize: 12 }
                width: 44
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}
