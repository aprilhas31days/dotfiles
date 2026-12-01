import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../lib" as Lib

RowLayout {
    spacing: 4

    readonly property var  bat:      UPower.displayDevice
    readonly property bool charging: bat?.state === UPowerDeviceState.Charging
                                  || bat?.state === UPowerDeviceState.PendingCharge
                                  || bat?.state === UPowerDeviceState.FullyCharged
    readonly property int  level:    Math.round((bat?.percentage ?? 1.0) * 100)

    readonly property color stateColor:
        charging    ? Lib.Palette.sage
      : level <= 15 ? Lib.Palette.red
      : level <= 30 ? Lib.Palette.amber
      :               Lib.Palette.secondary

    // Charging bolt — only when plugged in
    Text {
        visible: parent.charging
        text:    "󱐋"
        color:   Lib.Palette.sage
        font { family: "JetBrainsMono Nerd Font"; pixelSize: 12 }
    }

    // Battery level icon
    Text {
        text: parent.level > 90 ? "󰁹"
            : parent.level > 70 ? "󰂁"
            : parent.level > 50 ? "󰁿"
            : parent.level > 30 ? "󰁽"
            : parent.level > 15 ? "󰁻"
            :                     "󰂃"
        color: parent.stateColor
        font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
    }

    // Percentage
    Text {
        text:  parent.level + "%"
        color: parent.stateColor
        font { family: Lib.Palette.font; pixelSize: 12 }
    }
}
