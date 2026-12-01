import Quickshell
import QtQuick
import QtQuick.Layouts
import "../lib" as Lib

PanelWindow {
    id: root
    required property var screen

    anchors { top: true; left: true; right: true }
    exclusionMode: ExclusionMode.Auto
    implicitHeight: 36
    color: "transparent"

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

        Island {
            anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
            contentItem: RightIsland {}
        }
    }
}
