import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Widgets
import "../lib" as Lib

AbstractButton {
    id: root
    property string iconName

    implicitWidth:  28
    implicitHeight: 28

    contentItem: IconImage {
        source:           Quickshell.iconPath(root.iconName)
        implicitSize:     18
        anchors.centerIn: parent
    }

    Rectangle {
        anchors.fill:  parent
        radius:        6
        color:         Lib.Palette.crimson
        opacity:       root.hovered ? 0.15 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }
}
