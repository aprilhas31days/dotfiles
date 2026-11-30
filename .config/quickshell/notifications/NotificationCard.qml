// Visual card for a single notification
// Low:      Line border, Muted text
// Normal:   2px solid Crimson, icon tile filled Crimson
// Critical: inverted (Bright bg, Void text, Red border)
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications
import "../lib" as Lib

Rectangle {
    id: root
    required property Notification notification
    readonly property Notification n: notification

    readonly property bool isCritical: n.urgency === NotificationUrgency.Critical
    readonly property bool isLow:      n.urgency === NotificationUrgency.Low

    implicitWidth:  340
    implicitHeight: row.implicitHeight + 24
    radius:         Lib.Palette.radius

    // Background
    color: isCritical ? Lib.Palette.bright : Lib.Palette.raised

    // Border — loud 2px solid for normal+critical, quiet Line for low
    border.width: isLow ? 1 : 2
    border.color: isCritical ? Lib.Palette.red
                : isLow      ? Lib.Palette.line
                :              Lib.Palette.crimson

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
            radius:         Lib.Palette.radiusSm
            color:          iconColor()
            Layout.alignment: Qt.AlignTop

            function iconColor() {
                if (root.isCritical) return Lib.Palette.red
                if (root.isLow)      return Lib.Palette.void_
                // kind-based for normal
                const h = root.n.appName.toLowerCase()
                if (h.includes("battery") || h.includes("power")) return Lib.Palette.amber
                if (h.includes("error") || h.includes("fail"))    return Lib.Palette.red
                if (h.includes("done") || h.includes("success"))  return Lib.Palette.sage
                return Lib.Palette.crimson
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
                color:   root.isCritical ? Lib.Palette.void_ : Lib.Palette.bright
                font { family: Lib.Palette.font; pixelSize: 13; weight: Font.Medium }
                elide:   Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                text:    n.body
                color:   root.isCritical ? "#4a3550" : Lib.Palette.secondary
                font { family: Lib.Palette.font; pixelSize: 12 }
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                visible: text !== ""
            }
        }
    }
}
