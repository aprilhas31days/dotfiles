import QtQuick
import QtQuick.Controls
import "../lib" as Lib

AbstractButton {
    id: root
    property string iconSource
    property int    size: 28

    implicitWidth:  size
    implicitHeight: size

    contentItem: Image {
        source:     "image://icon/" + root.iconSource
        sourceSize: Qt.size(root.size - 10, root.size - 10)
        fillMode:   Image.PreserveAspectFit
        opacity:    root.hovered ? 1.0 : 0.6
        Behavior on opacity { NumberAnimation { duration: 100 } }
    }
}
