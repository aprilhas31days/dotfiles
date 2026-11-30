import Quickshell
import Quickshell.Hyprland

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
}
