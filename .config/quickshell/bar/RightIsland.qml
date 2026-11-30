import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import "../lib" as Lib

RowLayout {
    spacing: 8

    // Tray chevron — only shown when apps have tray icons
    TrayChevron {
        visible: (SystemTray.items.values?.length ?? 0) > 0
    }

    // Separator
    Rectangle {
        width: 1; height: 14
        color: Lib.Palette.line
        visible: (SystemTray.items.values?.length ?? 0) > 0
    }

    // Wi-Fi glyph
    Text {
        text:  "󰤨"
        color: Lib.Palette.secondary
        font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
    }

    // Volume glyph
    Text {
        text:  "󰕾"
        color: Lib.Palette.secondary
        font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
    }

    // Battery
    BatteryWidget {}
}
