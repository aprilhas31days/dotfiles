import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../lib" as Lib

RowLayout {
    spacing: 8

    Text {
        text:  "󰤨"
        color: Lib.Palette.secondary
        font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
    }

    Text {
        text:  "󰕾"
        color: Lib.Palette.secondary
        font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
    }

    BatteryWidget {}
}
