// Center island — song capsule, visible only while music is playing
// Four looping bars animate while playing; go flat when paused.
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import ".."

Island {
    id: root

    readonly property bool isPlaying: !CalmMode.active
                                   && mpris.player?.playbackState === MprisPlaybackState.Playing

    MprisController { id: mpris }

    contentItem: RowLayout {
        spacing: 9

        // Animated equalizer bars
        Row {
            spacing: 2
            Repeater {
                model: [0.3, 0.9, 0.5, 0.75]

                Rectangle {
                    required property real modelData
                    property real phase: modelData

                    width:  3
                    height: 18
                    radius: 2
                    color:  Palette.crimson
                    transformOrigin: Item.Bottom
                    anchors.verticalCenter: parent?.verticalCenter

                    SequentialAnimation on scaleY {
                        running:  root.isPlaying
                        loops:    Animation.Infinite
                        NumberAnimation { to: 0.85; duration: 400 + index * 100; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 0.25; duration: 400 + index * 100; easing.type: Easing.InOutSine }
                    }

                    // flat when paused
                    NumberAnimation on scaleY {
                        running: !root.isPlaying
                        to:      0.4
                        duration: 200
                    }

                    Component.onCompleted: scaleY = phase
                }
            }
        }

        Text {
            text:  mpris.player?.trackTitle ?? ""
            color: Palette.secondary
            font { family: Palette.font; pixelSize: 12 }
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    // Open media popup on click
    TapHandler {
        onTapped: mediaPopup.toggle()
    }
}
