import QtQuick
import QtQuick.Controls
import Quickshell.Services.SystemTray
import "../lib" as Lib

AbstractButton {
    id: root
    implicitWidth: 26
    implicitHeight: 24

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Qt.rgba(Lib.Palette.crimson.r, Lib.Palette.crimson.g, Lib.Palette.crimson.b, 0.16)

        Text {
            anchors.centerIn: parent
            text:  "›"
            color: Lib.Palette.crimson
            font { pixelSize: 16 }
        }
    }
}
