import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import "../lib" as Lib

RowLayout {
    spacing: 6

    Repeater {
        model: [1, 2, 3, 4, 5]

        delegate: Rectangle {
            required property int modelData

            readonly property bool active: Hyprland.focusedWorkspace?.id === modelData
            readonly property bool hasWindows: {
                for (const t of (Hyprland.toplevels?.values ?? [])) {
                    if (t.workspace?.id === modelData) return true
                }
                return false
            }

            implicitWidth:  active ? 22 : 8
            implicitHeight: 8
            radius: 4

            color: active     ? Lib.Palette.crimson
                 : hasWindows ? Lib.Palette.violet
                 :              Lib.Palette.line

            Behavior on implicitWidth { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            Behavior on color         { ColorAnimation  { duration: 150 } }
        }
    }
}
