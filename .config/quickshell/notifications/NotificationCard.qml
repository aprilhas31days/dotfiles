// Visual card for a single notification
// Low:      Line border, Muted text
// Normal:   2px solid Crimson, icon tile filled Crimson
// Critical: inverted (Bright bg, Void text, Red border)
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications
import ".."

Rectangle {
    id: root
    required property Notification notification
    readonly property Notification n: notification

    readonly property bool isCritical: n.urgency === NotificationUrgency.Critical
    readonly property bool isLow:      n.urgency === NotificationUrgency.Low

    implicitWidth:  340
    implicitHeight: row.implicitHeight + 24
    radius:         Palette.radius

    // Background
    color: isCritical ? Palette.bright : Palette.raised

    // Border — loud 2px solid for normal+critical, quiet Line for low
    border.width: isLow ? 1 : 2
    border.color: isCritical ? Palette.red
                : isLow      ? Palette.line
                :              Palette.crimson

    RowLayout {
        id: row
        anchors {
            left:            parent.left
            right:           parent.right
            verticalCenter:  parent.verticalCenter
            margins:         14
        }
        spacing: 12

        // Icon tile
        Rectangle {
            implicitWidth:  40
            implicitHeight: 40
            radius:         Palette.radiusSm
            color:          iconColor()
            Layout.alignment: Qt.AlignTop

            function iconColor() {
                if (root.isCritical) return Palette.red
                if (root.isLow)      return Palette.void_
                // kind-based for normal
                const h = root.n.appName.toLowerCase()
                if (h.includes("battery") || h.includes("power")) return Palette.amber
                if (h.includes("error") || h.includes("fail"))    return Palette.red
                if (h.includes("done") || h.includes("success"))  return Palette.sage
                return Palette.crimson
            }

            Image {
                anchors.centerIn: parent
                source:   n.appIcon ? "image://icon/" + n.appIcon : ""
                sourceSize: Qt.size(22, 22)
                fillMode: Image.PreserveAspectFit
                visible:  n.appIcon !== ""
            }
        }

        // Text
        ColumnLayout {
            spacing: 2
            Layout.fillWidth: true

            Text {
                text:    n.summary
                color:   root.isCritical ? Palette.void_ : Palette.bright
                font { family: Palette.font; pixelSize: 13; weight: Font.Medium }
                elide:   Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text:    n.body
                color:   root.isCritical ? "#4a3550" : Palette.secondary
                font { family: Palette.font; pixelSize: 12 }
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                visible: text !== ""
            }
        }
    }
}
