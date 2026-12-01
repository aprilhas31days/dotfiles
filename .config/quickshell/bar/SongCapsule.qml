import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import "../lib" as Lib
import "../media"

Island {
    id: root

    MediaPopup { id: mediaPopup }

    readonly property var player: {
        for (let p of (Mpris.players.values ?? [])) {
            if (p.playbackState === MprisPlaybackState.Playing) return p
        }
        return Mpris.players.values?.[0] ?? null
    }

    readonly property bool isPlaying: !Lib.CalmMode.active
                                   && player?.playbackState === MprisPlaybackState.Playing

    visible: isPlaying || (player !== null && !Lib.CalmMode.active)

    contentItem: RowLayout {
        spacing: 9

        Row {
            spacing: 2
            Repeater {
                model: 4
                Item {
                    required property int index
                    width: 3; height: 18
                    anchors.verticalCenter: parent?.verticalCenter

                    Rectangle {
                        id: bar
                        width: parent.width; height: parent.height
                        radius: 2
                        color: Lib.Palette.crimson
                        transformOrigin: Item.Bottom

                        property real barScale: 0.3 + index * 0.15

                        transform: Scale {
                            id: barScaleT
                            origin.x: bar.width / 2
                            origin.y: bar.height
                            yScale: bar.barScale
                        }

                        SequentialAnimation on barScale {
                            running: root.isPlaying
                            loops:   Animation.Infinite
                            NumberAnimation { to: 0.85; duration: 400 + index * 100; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 0.25; duration: 400 + index * 100; easing.type: Easing.InOutSine }
                        }
                        NumberAnimation on barScale {
                            running: !root.isPlaying
                            to: 0.4; duration: 200
                        }
                    }
                }
            }
        }

        Text {
            text:  root.player?.trackTitle ?? ""
            color: Lib.Palette.secondary
            font { family: Lib.Palette.font; pixelSize: 12 }
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    TapHandler { onTapped: mediaPopup.toggle() }
}
