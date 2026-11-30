// Center island — fixed clock, no seconds
import QtQuick
import QtQuick.Layouts
import "../lib" as Lib

RowLayout {
    spacing: 10

    Text {
        text:  Qt.formatTime(new Date(), "hh:mm")
        color: Lib.Palette.bright
        font { family: Lib.Palette.font; pixelSize: 13; weight: Font.Medium }

        Timer {
            interval: 10000
            running:  true
            repeat:   true
            onTriggered: parent.text = Qt.formatTime(new Date(), "hh:mm")
        }
    }

    Text {
        text:  Qt.formatDate(new Date(), "ddd d MMM")
        color: Lib.Palette.muted
        font { family: Lib.Palette.font; pixelSize: 12 }

        Timer {
            interval: 60000
            running:  true
            repeat:   true
            onTriggered: parent.text = Qt.formatDate(new Date(), "ddd d MMM")
        }
    }
}
