// Right island — tray chevron (when apps exist), wifi, volume, battery
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import ".."

RowLayout {
    spacing: 2

    // Tray chevron — only shown when apps have tray icons
    TrayChevron {
        visible: SystemTray.items.count > 0
    }

    // Wi-Fi
    IconBtn { iconName: "network-wireless-symbolic" }

    // Volume
    IconBtn { iconName: "audio-volume-high-symbolic" }

    // Battery
    BatteryWidget {}
}
