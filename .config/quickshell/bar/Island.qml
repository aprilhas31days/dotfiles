// Reusable bar island — solid Void pill with calm (25%) Crimson border
import QtQuick
import QtQuick.Layouts
import "../lib" as Lib

Rectangle {
    id: root
    property alias contentItem: loader.sourceComponent

    implicitWidth:  loader.implicitWidth  + 24
    implicitHeight: 34
    radius:         Lib.Palette.radius
    color:          Lib.Palette.void_
    border.color:   Lib.Palette.borderCalm
    border.width:   1

    Loader {
        id: loader
        anchors.centerIn: parent
    }
}
