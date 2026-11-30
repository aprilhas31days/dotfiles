// Notification server — replaces dunst
// Urgency sets frame volume and timeout; kind sets icon color only.
// Cards appear top-centre, 8px below the bar.
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import ".."

NotificationServer {
    id: server
    keepOnReload: true

    // One popup window per active notification
    Variants {
        model: server.trackedNotifications

        delegate: PanelWindow {
            required property Notification modelData
            readonly property Notification n: modelData

            WlLayerSurface.layer:   WlLayerSurface.Layer.Overlay
            WlLayerSurface.anchors: WlLayerSurface.Anchors.Top
                                  | WlLayerSurface.Anchors.HorizontalCenter
            WlLayerSurface.margins.top: 44   // bar height + 8px gap

            width:  360
            height: card.implicitHeight + 2  // +2 for border
            color:  "transparent"

            // ── Auto-dismiss timer ────────────────────────
            Timer {
                id: dismissTimer
                // low=4s, normal=7s, critical=0 (never)
                interval: n.urgency === NotificationUrgency.Critical ? 0
                        : n.urgency === NotificationUrgency.Low      ? 4000
                        :                                              7000
                running:  interval > 0
                onTriggered: n.dismiss()
            }

            // ── Slide-in / slide-out ─────────────────────
            property real slideY: -20
            NumberAnimation on slideY {
                from:     -10; to: 0
                duration: 200
                easing.type: Easing.OutCubic
                running: true
            }

            // ── Card ──────────────────────────────────────
            NotificationCard {
                id: card
                notification: n
                anchors {
                    top:              parent.top
                    horizontalCenter: parent.horizontalCenter
                }
                transform: Translate { y: slideY }

                // 6px Void outline separates card from window behind it
                Rectangle {
                    anchors.fill:   parent
                    anchors.margins: -6
                    color:          "transparent"
                    border.color:   Palette.void_
                    border.width:   6
                    radius:         Palette.radius + 6
                    z:              -1
                }
            }

            // Dismiss on left-click
            TapHandler { onTapped: n.dismiss() }
        }
    }
}
