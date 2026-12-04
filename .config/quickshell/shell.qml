import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import "./lib" as Lib
import "./bar"
import "./notifications"
import "./media"
import "./launcher"
import "./lockscreen"

ShellRoot {
    Variants {
        model: Quickshell.screens
        delegate: Scope {
            required property var modelData
            Bar { screen: modelData; osd: osd }
        }
    }

    NotificationServer {}

    OSD { id: osd }

    Launcher { id: launcher }

    // Calm mode → Hyprland IPC
    Connections {
        target: Lib.CalmMode
        function onActiveChanged() {
            const calm = Lib.CalmMode.active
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
        function showBrightness(value: int) { osd.showBrightness(value) }
        function showVolume(value: int, muted: bool) { osd.showVolume(value, muted) }
    }

    Lockscreen { id: lockscreen }

    IpcHandler {
        target: "lockscreen"
        function lock() { lockscreen.lock() }
    }
}
