// CalmMode singleton — battery-triggered, manual override
// Three states: Auto (on battery), On (always), Off (never)
// All animated components read CalmMode.active.
pragma Singleton
import Quickshell
import QtQuick
import Quickshell.Io

Singleton {
    id: root

    // "auto" | "on" | "off"
    property string override_: "auto"

    readonly property bool active:    override_ === "on"  ? true
                                    : override_ === "off" ? false
                                    : _onBattery

    // Poll AC status every 30s
    property bool _onBattery: false
    readonly property bool onBattery: _onBattery

    property var _timer: Timer {
        interval: 30000
        running:  true
        repeat:   true
        triggeredOnStart: true
        onTriggered: _proc.running = true
    }

    property var _proc: Process {
        command: ["sh", "-c", "cat /sys/class/power_supply/AC*/online 2>/dev/null | head -1"]
        stdout: StdioCollector {
            onStreamFinished: root._onBattery = text.trim() === "0"
        }
    }

    function setOverride(value) { override_ = value }
}
