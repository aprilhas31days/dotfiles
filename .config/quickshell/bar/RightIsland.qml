import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../lib" as Lib

RowLayout {
    id: rightIsland
    spacing: 8

    // Passed in by Bar.qml so BluetoothPopup (a PopupWindow) lives
    // outside any layout where it would be sized incorrectly.
    property var btPopup: null

    Component.onCompleted: { if (btPopup) btPopup.anchorItem = btButton }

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

    Text {
        text:  "󰕾"
        color: Lib.Palette.secondary
        font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
    }

    BatteryWidget {}
}
