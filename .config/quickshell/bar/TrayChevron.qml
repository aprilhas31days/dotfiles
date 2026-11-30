import QtQuick
import QtQuick.Controls
import Quickshell.Services.SystemTray
import ".."

AbstractButton {
    id: root
    implicitWidth: 26
    implicitHeight: 24

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: Qt.rgba(Palette.crimson.r, Palette.crimson.g, Palette.crimson.b, 0.16)

        Text {
            anchors.centerIn: parent
            text:  "›"
            color: Palette.crimson
            font { pixelSize: 16 }
        }
    }
}
