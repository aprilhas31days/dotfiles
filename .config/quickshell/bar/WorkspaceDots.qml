// Left island — workspace dots
// active = wide Crimson pill, with windows = Violet dot, empty = Line dot
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import ".."

RowLayout {
    spacing: 6

    Repeater {
        model: Hyprland.workspaces.values

        delegate: Rectangle {
            required property var modelData

            readonly property bool active:      modelData.id === Hyprland.focusedMonitor?.activeWorkspace?.id
            readonly property bool hasWindows:  modelData.clientCount > 0

            width:  active ? 22 : 8
            height: 8
            radius: 4

            color: active      ? Palette.crimson
                 : hasWindows  ? Palette.violet
                 :               Palette.line

            Behavior on width {
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
            }
            Behavior on color {
                ColorAnimation { duration: 150 }
            }
        }
    }
}
