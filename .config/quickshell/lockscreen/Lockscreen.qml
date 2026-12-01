import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.Pam
import QtQuick
import QtQuick.Layouts
import "../lib" as Lib

WlSessionLock {
    id: root

    property string pendingPassword: ""

    function lock() { root.locked = true }

    PamContext {
        id: pam
        config: "hyprlock"
        user:   "april"

        onResponseRequiredChanged: {
            if (responseRequired && root.pendingPassword !== "") {
                pam.respond(root.pendingPassword)
                root.pendingPassword = ""
            }
        }

        onCompleted: (result) => {
            if (result === PamResult.Success) {
                root.unlock()
            } else {
                pwBox.authFailed = true
                pwInput.text = ""
            }
        }
    }

    WlSessionLockSurface {
        Image {
            anchors.fill: parent
            source:       "/home/april/wallpapers/eyes-static.png"
            fillMode:     Image.PreserveAspectCrop
        }

        Rectangle {
            anchors.fill: parent
            color:        Qt.rgba(0.039, 0.024, 0.063, 0.64)
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 0

            Text {
                id: clockText
                Layout.alignment: Qt.AlignHCenter
                text:  Qt.formatTime(new Date(), "hh:mm")
                color: Lib.Palette.bright
                font { family: Lib.Palette.font; pixelSize: 64; weight: Font.Medium }
                Timer { interval: 10000; running: true; repeat: true; onTriggered: clockText.text = Qt.formatTime(new Date(), "hh:mm") }
            }

            Text {
                id: dateText
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 8
                text:  Qt.formatDate(new Date(), "dddd, d MMMM")
                color: Lib.Palette.secondary
                font { family: Lib.Palette.font; pixelSize: 14 }
                Timer { interval: 60000; running: true; repeat: true; onTriggered: dateText.text = Qt.formatDate(new Date(), "dddd, d MMMM") }
            }

            Rectangle {
                id: pwBox
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 18
                width: 260; height: 46
                radius: 12
                color:  Qt.rgba(0.039, 0.024, 0.063, 0.8)
                border.color: authFailed ? Lib.Palette.red : Lib.Palette.borderMid
                border.width: 1

                property bool authFailed: false

                RowLayout {
                    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                    spacing: 10

                    Text {
                        text:  "󰌾"
                        color: pwBox.authFailed ? Lib.Palette.red : Lib.Palette.muted
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 }
                    }

                    Row {
                        Layout.fillWidth: true
                        spacing: 7
                        Repeater {
                            model: pwInput.text.length
                            Rectangle {
                                width: 8; height: 8; radius: 4
                                color: pwBox.authFailed ? Lib.Palette.red : Lib.Palette.crimson
                            }
                        }
                    }
                }

                TextInput {
                    id: pwInput
                    anchors.fill: parent
                    echoMode:     TextInput.Password
                    color:        "transparent"
                    focus:        true
                    onTextEdited: pwBox.authFailed = false
                    Keys.onReturnPressed: {
                        root.pendingPassword = text
                        pam.start()
                    }
                    Keys.onEscapePressed: {
                        text = ""
                        pwBox.authFailed = false
                    }
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 8
                text:    "Wrong password"
                color:   Lib.Palette.red
                font { family: Lib.Palette.font; pixelSize: 12 }
                visible: pwBox.authFailed
            }

            SongCard {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 24
                visible: !Lib.CalmMode.active && (Mpris.players.values?.length ?? 0) > 0
            }
        }
    }
}
