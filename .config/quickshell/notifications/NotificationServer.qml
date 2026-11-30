import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import "../lib" as Lib

QtObject {
    id: root

    property var _server: NotificationServer {
        id: server
        keepOnReload: true
    }

    property var _variants: Variants {
        model: server.trackedNotifications.values

        delegate: PanelWindow {
            required property Notification modelData
            readonly property Notification n: modelData

            anchors {
                top: true
                left: true
                right: true
            }
            margins.top: 44
            exclusionMode: ExclusionMode.Ignore

            height: card.implicitHeight + 2
            color:  "transparent"

            Timer {
                interval: n.urgency === NotificationUrgency.Critical ? 0
                        : n.urgency === NotificationUrgency.Low      ? 4000
                        :                                              7000
                running:  interval > 0
                onTriggered: n.dismiss()
            }

            property real slideY: 0
            NumberAnimation on slideY {
                from: -10; to: 0; duration: 200
                easing.type: Easing.OutCubic
                running: true
            }

            NotificationCard {
                id: card
                notification: n
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                transform: Translate { y: slideY }

                Rectangle {
                    anchors.fill:    parent
                    anchors.margins: -6
                    color:           "transparent"
                    border.color:    Lib.Palette.void_
                    border.width:    6
                    radius:          Lib.Palette.radius + 6
                    z: -1
                }
            }

            TapHandler { onTapped: n.dismiss() }
        }
    }
}
