import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import ".."

RowLayout {
    spacing: 3

    readonly property var  bat:      UPower.displayDevice
    readonly property bool charging: bat?.state === UPowerDeviceState.Charging
                                  || bat?.state === UPowerDeviceState.PendingCharge
    readonly property int  level:    Math.round((bat?.percentage ?? 1.0) * 100)

    readonly property color stateColor:
        charging    ? Palette.sage
      : level <= 15 ? Palette.red
      : level <= 30 ? Palette.amber
      :               Palette.bright

    Text {
        text:  level + "%"
        color: parent.stateColor
        font { family: Palette.font; pixelSize: 12 }
    }
}
