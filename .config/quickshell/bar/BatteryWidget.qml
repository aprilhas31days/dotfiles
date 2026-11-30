// Battery percentage with color states
// Sage = charging, Amber = ≤30%, Red = ≤15%, Bright = normal
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import ".."

RowLayout {
    id: root
    spacing: 3

    property int   level:    100
    property bool  charging: false

    readonly property color stateColor:
        charging         ? Palette.sage
      : level <= 15      ? Palette.red
      : level <= 30      ? Palette.amber
      :                    Palette.bright

    // Poll UPower via sysfs — cheap and dependency-free
    Timer {
        interval: 30000
        running:  true
        repeat:   true
        triggeredOnStart: true
        onTriggered: batteryProc.running = true
    }

    Process {
        id: batteryProc
        command: ["sh", "-c",
            "cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -1; " +
            "cat /sys/class/power_supply/BAT*/status 2>/dev/null | head -1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n")
                if (lines.length >= 1) root.level    = parseInt(lines[0]) || 100
                if (lines.length >= 2) root.charging = lines[1].trim() === "Charging"
            }
        }
    }

    Image {
        source: {
            if (root.charging)   return "image://icon/battery-caution-charging-symbolic"
            if (root.level <= 15) return "image://icon/battery-caution-symbolic"
            if (root.level <= 30) return "image://icon/battery-low-symbolic"
            return "image://icon/battery-good-symbolic"
        }
        sourceSize:  Qt.size(18, 18)
        fillMode:    Image.PreserveAspectFit

        // tint via ColorOverlay would need Qt.labs; use opacity trick instead
    }

    Text {
        text:  root.level + "%"
        color: root.stateColor
        font { family: Palette.font; pixelSize: 12 }
    }
}
