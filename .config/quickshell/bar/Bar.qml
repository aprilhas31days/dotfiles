import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import ".."

PanelWindow {
    id: root
    required property var screen

    WlLayerSurface.layer:          WlLayerSurface.Layer.Top
    WlLayerSurface.exclusiveZone:  height
    WlLayerSurface.anchors:        WlLayerSurface.Anchors.Top
                                 | WlLayerSurface.Anchors.Left
                                 | WlLayerSurface.Anchors.Right

    height: 36
    color:  "transparent"

    // ── Three floating islands ────────────────────────────
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin:  8
        anchors.rightMargin: 8
        spacing: 0

        // Left island — workspaces
        Island {
            Layout.alignment: Qt.AlignVCenter
            contentItem: WorkspaceDots {}
        }

        Item { Layout.fillWidth: true }

        // Center island — clock (always) + song capsule (while playing)
        RowLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: 8

            Island {
                contentItem: Clock {}
            }

            SongCapsule {
                visible: SongCapsule.isPlaying
            }
        }

        Item { Layout.fillWidth: true }

        // Right island — tray chevron, wifi, volume, battery
        Island {
            Layout.alignment: Qt.AlignVCenter
            contentItem: RightIsland {}
        }
    }
}
