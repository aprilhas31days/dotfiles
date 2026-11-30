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

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin:  8
        anchors.rightMargin: 8
        spacing: 0

        Island {
            Layout.alignment: Qt.AlignVCenter
            contentItem: WorkspaceDots {}
        }

        Item { Layout.fillWidth: true }

        RowLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: 8

            Island { contentItem: Clock {} }

            SongCapsule {}
        }

        Item { Layout.fillWidth: true }

        Island {
            Layout.alignment: Qt.AlignVCenter
            contentItem: RightIsland {}
        }
    }
}
