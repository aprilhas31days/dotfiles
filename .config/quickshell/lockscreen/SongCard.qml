// Lockscreen song card — art, title, artist, karaoke lyric line,
// scrolling waveform canvas, progress line, playback controls
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import "../lib" as Lib

Rectangle {
    id: root

    property alias player: _mpris.player
    MprisController { id: _mpris }

    width:  310
    implicitHeight: col.implicitHeight + 26
    radius: 16
    color:  Qt.rgba(Lib.Palette.raised.r, Lib.Palette.raised.g, Lib.Palette.raised.b, 0.92)
    border.color: Lib.Palette.borderCalm
    border.width: 1

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 13 }
        spacing: 0

        // Art + title row
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                width: 46; height: 46; radius: 10
                color: Lib.Palette.line

                Image {
                    anchors.fill: parent
                    anchors.margins: 1
                    source:   root.player?.trackArtUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    visible:  source !== ""
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    text:  root.player?.trackTitle ?? ""
                    color: Lib.Palette.bright
                    font { family: Lib.Palette.font; pixelSize: 14; weight: Font.Medium }
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    text:  root.player?.trackArtists?.join(", ") ?? ""
                    color: Lib.Palette.secondary
                    font { family: Lib.Palette.font; pixelSize: 12 }
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
        }

        // Lyric line (karaoke sweep — static placeholder without timed source)
        Item {
            Layout.fillWidth: true
            Layout.topMargin: 10
            height: 20
            visible: root.player !== null

            Text {
                id: lyricBase
                anchors.left: parent.left
                text:  "♪ · · ·"
                color: Lib.Palette.muted
                font { family: Lib.Palette.font; pixelSize: 14 }
            }

            // Crimson sweep overlay
            Rectangle {
                anchors.left: lyricBase.left
                anchors.top:  lyricBase.top
                width:  lyricSweep.progress * lyricBase.width
                height: lyricBase.height
                color:  "transparent"
                clip:   true

                Text {
                    text:  lyricBase.text
                    color: Lib.Palette.bright
                    font:  lyricBase.font
                }

                NumberAnimation on width {
                    id: lyricSweep
                    property real progress: 0
                    from:     0
                    to:       lyricBase.width
                    duration: 4500
                    loops:    Animation.Infinite
                    running:  root.player?.playbackState === MprisPlaybackState.Playing
                }
            }
        }

        // Waveform canvas
        Canvas {
            id: waveCanvas
            Layout.fillWidth: true
            Layout.topMargin: 10
            height: 40

            property real phase: 0
            Timer {
                interval: 50
                running:  root.player?.playbackState === MprisPlaybackState.Playing
                repeat:   true
                onTriggered: { waveCanvas.phase += 0.1; waveCanvas.requestPaint() }
            }

            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                const N = 56, bw = 3, sp = (width - bw) / (N - 1)
                for (let j = 0; j < N; j++) {
                    const k    = j - phase
                    const v    = 0.15 + 0.7 * (0.5 + 0.3 * Math.sin(k * 0.9) + 0.2 * Math.sin(k * 2.1 + 1.7))
                    const H    = 4 + v * (height - 8)
                    const x    = width - bw - j * sp
                    const al   = j === 0 ? 1.0 : 0.15 + 0.85 * (x / width)
                    ctx.fillStyle = j === 0
                        ? "rgba(237,229,245,1)"
                        : `rgba(214,72,106,${al.toFixed(2)})`
                    const y = (height - H) / 2
                    ctx.beginPath()
                    ctx.roundRect(x, y, bw, H, 1.5)
                    ctx.fill()
                }
            }
        }

        // Progress bar
        Rectangle {
            Layout.fillWidth: true
            Layout.topMargin: 6
            height: 3; radius: 2
            color: Lib.Palette.void_

            Rectangle {
                width:  parent.width * ((root.player?.position ?? 0) / Math.max(root.player?.length ?? 1, 1))
                height: parent.height
                radius: parent.radius
                color:  Lib.Palette.crimson
                Behavior on width { NumberAnimation { duration: 1000 } }
            }
        }

        // Time stamps
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 3
            Text { text: formatTime(root.player?.position ?? 0); color: Lib.Palette.muted; font { family: Lib.Palette.font; pixelSize: 11 } }
            Item  { Layout.fillWidth: true }
            Text { text: formatTime(root.player?.length   ?? 0); color: Lib.Palette.muted; font { family: Lib.Palette.font; pixelSize: 11 } }
        }

        // Controls
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 6
            Layout.bottomMargin: 0
            spacing: 12

            MediaBtn { icon: "media-skip-backward-symbolic"; size: 30; onClicked: root.player?.previous() }

            Rectangle {
                width: 38; height: 38; radius: 19
                color: Lib.Palette.crimson
                Image {
                    anchors.centerIn: parent
                    source: (root.player?.playbackState === MprisPlaybackState.Playing)
                            ? "image://icon/media-playback-pause-symbolic"
                            : "image://icon/media-playback-start-symbolic"
                    sourceSize: Qt.size(22, 22)
                    fillMode:   Image.PreserveAspectFit
                }
                TapHandler { onTapped: root.player?.togglePlaying() }
            }

            MediaBtn { icon: "media-skip-forward-symbolic"; size: 30; onClicked: root.player?.next() }
        }
    }

    function formatTime(secs) {
        const m = Math.floor(secs / 60)
        const s = Math.floor(secs % 60)
        return m + ":" + (s < 10 ? "0" : "") + s
    }
}
