import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

ShellRoot {
    // One bar per screen
    Variants {
        model: Quickshell.screens
        delegate: QtObject {
            required property var modelData
            Bar { screen: modelData }
        }
    }

    // Global singletons — one instance each
    NotificationServer {}
    Launcher       { visible: false }
    Lockscreen     { visible: false }

    // ── Calm mode → Hyprland IPC ─────────────────────────
    // When calm activates: blur off, windows opaque.
    // When calm deactivates: blur on, windows 0.9.
    Connections {
        target: CalmMode
        function onActiveChanged() {
            const calm = CalmMode.active
            HyprlandIpc.dispatch("keyword decoration:blur:enabled " + (calm ? "false" : "true"))
            HyprlandIpc.dispatch("keyword decoration:active_opacity "   + (calm ? "1.0" : "0.9"))
            HyprlandIpc.dispatch("keyword decoration:inactive_opacity " + (calm ? "1.0" : "0.9"))
        }
    }
}
