// Generic icon button for the right island
import QtQuick
import QtQuick.Controls
import ".."

AbstractButton {
    id: root
    property string iconName

    implicitWidth:  28
    implicitHeight: 28

    contentItem: Image {
        source:               "image://icon/" + root.iconName
        sourceSize:           Qt.size(18, 18)
        anchors.centerIn:     parent
        fillMode:             Image.PreserveAspectFit
    }

    Rectangle {
        anchors.fill:  parent
        radius:        6
        color:         Palette.crimson
        opacity:       root.hovered ? 0.15 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }
}
