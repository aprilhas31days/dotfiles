import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import "../lib" as Lib

RowLayout {
    spacing: 6

    Repeater {
        model: Hyprland.workspaces

        delegate: Rectangle {
            required property var modelData

            readonly property bool active: modelData.id === Hyprland.focusedWorkspace?.id
            readonly property bool hasWindows: {
                if (!Hyprland.toplevels) return false
                for (let t of (Hyprland.toplevels.values ?? [])) {
                    if (t.workspace?.id === modelData.id) return true
                }
                return false
            }

            width:  active ? 22 : 8
            height: 8
            radius: 4

            color: active     ? Lib.Palette.crimson
                 : hasWindows ? Lib.Palette.violet
                 :              Lib.Palette.line

            Behavior on width  { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            Behavior on color  { ColorAnimation  { duration: 150 } }
        }
    }
}
