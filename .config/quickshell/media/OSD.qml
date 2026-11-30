import Quickshell
import QtQuick
import QtQuick.Layouts
import ".."

PanelWindow {
    id: root

    function showBrightness(value) { show("brightness", value) }
    function showVolume(value, muted) { show(muted ? "muted" : "volume", value) }

    anchors { bottom: true; left: true; right: true }
    margins.bottom: 32
    exclusionMode: ExclusionMode.Ignore

    implicitHeight: shown ? 52 : 0
    color:  "transparent"
    visible: shown

    property bool   shown:  false
    property string kind:   "volume"
    property int    value:  50

    property real slideY: shown ? 0 : 10
    Behavior on slideY { NumberAnimation { duration: shown ? 200 : 150; easing.type: shown ? Easing.OutCubic : Easing.InCubic } }

    Timer { id: hideTimer; interval: 1500; onTriggered: root.shown = false }

    function show(k, v) {
        kind = k; value = Math.max(0, Math.min(100, v))
        shown = true; hideTimer.restart()
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 260
        transform:    Translate { y: root.slideY }
        radius:       Palette.radius
        color:        Palette.raised
        border.color: Palette.borderMid
        border.width: 1

        RowLayout {
            anchors { fill: parent; margins: 16 }
            spacing: 12

            Text {
                text: root.kind === "brightness" ? "☀" : root.kind === "muted" ? "🔇" : "🔊"
                color: root.kind === "muted" ? Palette.muted : Palette.crimson
                font.pixelSize: 16
            }

            Rectangle {
                Layout.fillWidth: true
                height: 6; radius: 3; color: Palette.void_
                Rectangle {
                    width:  parent.width * (root.kind === "muted" ? 0.6 : root.value / 100)
                    height: parent.height; radius: parent.radius
                    color:  root.kind === "muted" ? Palette.line : Palette.crimson
                    Behavior on width { NumberAnimation { duration: 80 } }
                }
            }

            Text {
                text:  root.kind === "muted" ? "muted" : root.value + "%"
                color: root.kind === "muted" ? Palette.muted : Palette.bright
                font { family: Palette.font; pixelSize: 12 }
                width: 44; horizontalAlignment: Text.AlignRight
            }
        }
    }
}
