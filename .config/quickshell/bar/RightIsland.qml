import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../lib" as Lib

RowLayout {
    id: rightIsland
    spacing: 8

    property var btPopup:  null
    property var volPopup: null

    Component.onCompleted: {
        if (btPopup)  btPopup.anchorItem  = btButton
        if (volPopup) volPopup.anchorItem = volButton
    }

    // Bluetooth button
    Rectangle {
        id: btButton
        implicitWidth:  20; implicitHeight: 20
        color: "transparent"
        Text {
            anchors.centerIn: parent
            text:  btPopup ? btPopup.barIcon : "󰂯"
            color: (btPopup && btPopup.btOn) ? Lib.Palette.secondary : Lib.Palette.muted
            font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
        }
        HoverHandler { id: btHov }
        Rectangle {
            anchors.fill: parent; radius: 4
            color: Lib.Palette.crimson
            opacity: btHov.hovered ? 0.15 : 0
            Behavior on opacity { NumberAnimation { duration: 100 } }
        }
        TapHandler { onTapped: { if (btPopup) btPopup.toggle() } }
    }

    Text {
        text:  "󰤨"
        color: Lib.Palette.secondary
        font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
    }

    // Volume button
    Rectangle {
        id: volButton
        implicitWidth: 20; implicitHeight: 20
        color: "transparent"
        Text {
            anchors.centerIn: parent
            text:  volPopup ? volPopup.barIcon : "󰕾"
            color: (volPopup && !volPopup.volMuted) ? Lib.Palette.secondary : Lib.Palette.muted
            font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
        }
        HoverHandler { id: volHov }
        Rectangle {
            anchors.fill: parent; radius: 4
            color: Lib.Palette.crimson
            opacity: volHov.hovered ? 0.15 : 0
            Behavior on opacity { NumberAnimation { duration: 100 } }
        }
        TapHandler { onTapped: { if (volPopup) volPopup.toggle() } }
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: (event) => {
                if (volPopup) volPopup.scrollVolume(event.angleDelta.y > 0 ? 1 : -1)
            }
        }
    }

    BatteryWidget {}
}
