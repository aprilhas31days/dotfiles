import Quickshell
import QtQuick
import QtQuick.Layouts
import "../bluetooth"
import "../volume"
import "../lib" as Lib

PanelWindow {
    id: root
    required property var screen
    property var osd: null

    anchors { top: true; left: true; right: true }
    exclusionMode: ExclusionMode.Auto
    implicitHeight: 36
    color: "transparent"

    BluetoothPopup { id: btPopup }
    VolumePopup    { id: volPopup; osd: root.osd }

    Item {
        anchors.fill: parent

        WorkspaceDots {
            anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
        }

        RowLayout {
            anchors { horizontalCenter: parent.horizontalCenter; verticalCenter: parent.verticalCenter }
            spacing: 8

            Island { contentItem: Clock {} }
            SongCapsule {}
        }

        Rectangle {
            anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
            implicitWidth:  rightIsland.implicitWidth + 24
            implicitHeight: 34
            radius:      Lib.Palette.radius
            color:       Lib.Palette.void_
            border.color: Lib.Palette.borderCalm
            border.width: 1

            RightIsland {
                id: rightIsland
                anchors.centerIn: parent
                btPopup:  btPopup
                volPopup: volPopup
            }
        }
    }
}
