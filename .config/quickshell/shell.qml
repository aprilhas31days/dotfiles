import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import "./bar"
import "./notifications"
import "./media"
import "./launcher"

ShellRoot {
    Variants {
        model: Quickshell.screens
        delegate: Scope {
            required property var modelData
            Bar { screen: parent.modelData }
        }
    }

    NotificationServer {}

    OSD { id: osd }

    Launcher { id: launcher }

    // Calm mode → Hyprland IPC
    Connections {
        target: CalmMode
        function onActiveChanged() {
            const calm = CalmMode.active
            Hyprland.dispatch("keyword decoration:blur:enabled " + (calm ? "false" : "true"))
            Hyprland.dispatch("keyword decoration:active_opacity "   + (calm ? "1.0" : "0.9"))
            Hyprland.dispatch("keyword decoration:inactive_opacity " + (calm ? "1.0" : "0.9"))
        }
    }

    // IPC handlers
    IpcHandler {
        target: "launcher"
        function toggle() { launcher.toggle() }
    }

    IpcHandler {
        target: "osd"
        function showBrightness(value) { osd.showBrightness(parseInt(value)) }
        function showVolume(value, muted) { osd.showVolume(parseInt(value), muted === "true") }
    }
}
