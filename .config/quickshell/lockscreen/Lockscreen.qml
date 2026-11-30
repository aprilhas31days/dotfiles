// Lockscreen — replaces hyprlock
// Centred layout, 64% Void scrim over wallpaper.
// Clock · date · password field · song card (hidden in calm mode)
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts
import "../lib" as Lib

WlSessionLock {
    id: root

    WlSessionLockSurface {
        // ── Wallpaper + scrim ─────────────────────────────
        Image {
            anchors.fill: parent
            source:       wallpaperPath
            fillMode:     Image.PreserveAspectCrop
        }

        Rectangle {
            anchors.fill: parent
            color:        Qt.rgba(0.039, 0.024, 0.063, 0.64)  // Void at 64%
        }

        // ── Centred content ───────────────────────────────
        ColumnLayout {
            anchors.centerIn: parent
            spacing: 0

            // Clock
            Text {
                Layout.alignment: Qt.AlignHCenter
                text:  Qt.formatTime(new Date(), "hh:mm")
                color: Lib.Palette.bright
                font { family: Lib.Palette.font; pixelSize: 64; weight: Font.Medium }
                Timer { interval: 10000; running: true; repeat: true; onTriggered: parent.text = Qt.formatTime(new Date(), "hh:mm") }
            }

            // Date
            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 8
                text:  Qt.formatDate(new Date(), "dddd, d MMMM")
                color: Lib.Palette.secondary
                font { family: Lib.Palette.font; pixelSize: 14 }
                Timer { interval: 60000; running: true; repeat: true; onTriggered: parent.text = Qt.formatDate(new Date(), "dddd, d MMMM") }
            }

            // Password field
            Rectangle {
                Layout.alignment:    Qt.AlignHCenter
                Layout.topMargin:    18
                width: 260; height: 46
                radius: 12
                color:  Qt.rgba(0.039, 0.024, 0.063, 0.8)
                border.color: authFailed ? Lib.Palette.red : Lib.Palette.borderMid
                border.width: 1

                property bool authFailed: false

                RowLayout {
                    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                    spacing: 10

                    Image {
                        source:     "image://icon/changes-prevent-symbolic"
                        sourceSize: Qt.size(17, 17)
                        fillMode:   Image.PreserveAspectFit
                        opacity:    parent.parent.authFailed ? 0 : 0.5
                    }

                    // Dot indicators
                    Row {
                        Layout.fillWidth: true
                        spacing: 7
                        Repeater {
                            model: pwInput.text.length
                            Rectangle {
                                width: 8; height: 8; radius: 4
                                color: parent.parent.parent.parent.authFailed ? Lib.Palette.red : Lib.Palette.crimson
                            }
                        }
                    }
                }

                // Hidden real input
                TextInput {
                    id: pwInput
                    anchors.fill: parent
                    echoMode:     TextInput.Password
                    color:        "transparent"
                    Keys.onReturnPressed: root.authenticate(text)
                    Keys.onEscapePressed: { text = ""; parent.authFailed = false }
                }
            }

            // Auth fail message
            Text {
                Layout.alignment:   Qt.AlignHCenter
                Layout.topMargin:   8
                text:   "Wrong password. Try again"
                color:  Lib.Palette.red
                font { family: Lib.Palette.font; pixelSize: 12 }
                visible: authFailMsg
                property bool authFailMsg: false
            }

            // Song card (hidden in calm mode and when nothing plays)
            SongCard {
                Layout.alignment:   Qt.AlignHCenter
                Layout.topMargin:   20
                visible: !Lib.CalmMode.active && mpris.player !== null
                MprisController { id: mpris }
            }
        }
    }

    // Wire authentication result
    onAuthenticationComplete: (success) => {
        if (success) {
            root.unlock()
        } else {
            authFailMsg.authFailMsg = true
            pwInput.text = ""
        }
    }

    property string wallpaperPath: {
        const home = Process.env("HOME")
        return home + "/.config/hypr/scripts/wallpaper.sh"
    }
}
