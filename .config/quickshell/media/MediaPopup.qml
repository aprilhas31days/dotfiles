// Media popup — opens from the song capsule, closes on click-away
// Art · title · artist · source · progress · shuffle prev play next repeat
import Quickshell
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts
import "../lib" as Lib

PanelWindow {
    id: root
    property bool visible_: false

    function toggle() { visible_ = !visible_ }

    anchors { top: true; left: true; right: true }
    margins.top: 44
    exclusionMode: ExclusionMode.Ignore

    implicitHeight: visible_ ? card.implicitHeight + 2 : 1
    color:  "transparent"
    visible: visible_

    readonly property var player: {
        for (const p of (Mpris.players.values ?? [])) {
            if (p.playbackState === MprisPlaybackState.Playing) return p
        }
        return Mpris.players.values?.[0] ?? null
    }

    // Slide down 8px from capsule
    property real slideY: visible_ ? 0 : -8
    Behavior on slideY { NumberAnimation { duration: visible_ ? 200 : 150; easing.type: visible_ ? Easing.OutCubic : Easing.InCubic } }

    Rectangle {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        transform: Translate { y: root.slideY }

        implicitWidth:  340
        implicitHeight: content.implicitHeight + 28
        radius:         16
        color:          Lib.Palette.raised
        border.color:   Lib.Palette.borderMid
        border.width:   1

        ColumnLayout {
            id: content
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
            spacing: 0

            // Art + title row
            RowLayout {
                spacing: 14
                Layout.fillWidth: true

                Rectangle {
                    width: 84; height: 84
                    radius: 12
                    color: Lib.Palette.line

                    Image {
                        anchors.fill: parent
                        anchors.margins: 1
                        source:   root.player?.trackArtUrl ?? ""
                        fillMode: Image.PreserveAspectCrop
                        layer.enabled: true
                        layer.effect: null
                        visible: root.player?.trackArtUrl !== ""
                    }

                    Text {
                        anchors.centerIn: parent
                        text:  "♪"
                        color: Lib.Palette.muted
                        font.pixelSize: 32
                        visible: !root.player?.trackArtUrl
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    Text {
                        text:  root.player?.trackTitle  ?? "Nothing playing"
                        color: Lib.Palette.bright
                        font { family: Lib.Palette.font; pixelSize: 15; weight: Font.Medium }
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Text {
                        text:  root.player?.trackArtists?.join(", ") ?? ""
                        color: Lib.Palette.secondary
                        font { family: Lib.Palette.font; pixelSize: 13 }
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Text {
                        text:  root.player?.identity ?? ""
                        color: Lib.Palette.muted
                        font { family: Lib.Palette.font; pixelSize: 11 }
                        Layout.topMargin: 4
                    }
                }
            }

            // Progress bar
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 16
                spacing: 10

                Text {
                    text:  formatTime(root.player?.position ?? 0)
                    color: Lib.Palette.muted
                    font { family: Lib.Palette.font; pixelSize: 11 }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 4; radius: 2
                    color: Lib.Palette.void_

                    Rectangle {
                        width:  parent.width * ((root.player?.position ?? 0) / Math.max(root.player?.length ?? 1, 1))
                        height: parent.height
                        radius: parent.radius
                        color:  Lib.Palette.crimson
                        Behavior on width { NumberAnimation { duration: 1000 } }
                    }
                }

                Text {
                    text:  formatTime(root.player?.length ?? 0)
                    color: Lib.Palette.muted
                    font { family: Lib.Palette.font; pixelSize: 11 }
                }
            }

            // Controls
            RowLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 12
                Layout.bottomMargin: 0
                spacing: 8

                // Shuffle
                Rectangle {
                    width: 32; height: 32; radius: 8; color: "transparent"
                    Text { anchors.centerIn: parent; text: "󰒝"; color: Lib.Palette.muted; font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 } }
                    TapHandler { onTapped: root.player?.shuffle() }
                    HoverHandler { id: hShuffle }
                    Rectangle { anchors.fill: parent; radius: 8; color: Lib.Palette.crimson; opacity: hShuffle.hovered ? 0.12 : 0 }
                }

                // Previous
                Rectangle {
                    width: 36; height: 36; radius: 18; color: "transparent"
                    Text { anchors.centerIn: parent; text: "󰒮"; color: Lib.Palette.secondary; font { family: "JetBrainsMono Nerd Font"; pixelSize: 18 } }
                    TapHandler { onTapped: root.player?.previous() }
                    HoverHandler { id: hPrev }
                    Rectangle { anchors.fill: parent; radius: 18; color: Lib.Palette.crimson; opacity: hPrev.hovered ? 0.12 : 0 }
                }

                // Play/pause — filled Crimson pill
                Rectangle {
                    width: 46; height: 46; radius: 23
                    color: Lib.Palette.crimson
                    Text {
                        anchors.centerIn: parent
                        text: (root.player?.playbackState === MprisPlaybackState.Playing) ? "󰏤" : "󰐊"
                        color: Lib.Palette.bright
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 20 }
                    }
                    TapHandler { onTapped: root.player?.togglePlaying() }
                }

                // Next
                Rectangle {
                    width: 36; height: 36; radius: 18; color: "transparent"
                    Text { anchors.centerIn: parent; text: "󰒭"; color: Lib.Palette.secondary; font { family: "JetBrainsMono Nerd Font"; pixelSize: 18 } }
                    TapHandler { onTapped: root.player?.next() }
                    HoverHandler { id: hNext }
                    Rectangle { anchors.fill: parent; radius: 18; color: Lib.Palette.crimson; opacity: hNext.hovered ? 0.12 : 0 }
                }

                // Repeat
                Rectangle {
                    width: 32; height: 32; radius: 8; color: "transparent"
                    Text { anchors.centerIn: parent; text: "󰑖"; color: Lib.Palette.muted; font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 } }
                    TapHandler { onTapped: root.player?.repeat() }
                    HoverHandler { id: hRepeat }
                    Rectangle { anchors.fill: parent; radius: 8; color: Lib.Palette.crimson; opacity: hRepeat.hovered ? 0.12 : 0 }
                }
            }
        }
    }

    // Click-away to close
    TapHandler {
        onTapped: root.visible_ = false
    }

    function formatTime(secs) {
        const m = Math.floor(secs / 60)
        const s = Math.floor(secs % 60)
        return m + ":" + (s < 10 ? "0" : "") + s
    }
}
