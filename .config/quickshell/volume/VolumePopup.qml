import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts
import "../lib" as Lib

PopupWindow {
    id: root
    property bool visible_: false
    property Item anchorItem: null
    property var  osd: null

    readonly property string barIcon: {
        const sink = Pipewire.defaultAudioSink
        if (!sink?.audio) return "󰕾"
        if (sink.audio.muted) return "󰝟"
        const pct = Math.round(sink.audio.volume * 100)
        return pct === 0 ? "󰕿" : pct < 50 ? "󰖀" : "󰕾"
    }
    readonly property bool volMuted: Pipewire.defaultAudioSink?.audio?.muted ?? false

    function toggle()     { visible_ = !visible_ }
    function closePopup() { visible_ = false }

    function scrollVolume(delta) {
        const sink = Pipewire.defaultAudioSink
        if (!sink?.audio) return
        const newVol = Math.max(0, Math.min(1.0, sink.audio.volume + delta * 0.05))
        sink.audio.volume = newVol
        if (newVol > 0 && sink.audio.muted) sink.audio.muted = false
        if (osd) osd.showVolume(Math.round(newVol * 100), sink.audio.muted)
    }

    anchor {
        window: anchorItem ? anchorItem.QsWindow.window : null
        adjustment: PopupAdjustment.None
        gravity: Edges.Bottom | Edges.Right
        onAnchoring: {
            if (!anchorItem) return
            const pos = anchorItem.QsWindow.contentItem.mapFromItem(
                anchorItem,
                anchorItem.width - root.implicitWidth,
                anchorItem.height + 8
            )
            anchor.rect.x = pos.x
            anchor.rect.y = pos.y
        }
    }
    implicitWidth:  320
    implicitHeight: card.implicitHeight + 2
    color: "transparent"
    visible: visible_

    HyprlandFocusGrab {
        windows: [root]
        active: visible_
        onCleared: root.closePopup()
    }

    // Bind default sink/source so volume writes go through (nodes are discovered
    // but not proxied until tracked — without this all writes fail with "unbound").
    PwObjectTracker {
        objects: {
            const list = []
            if (Pipewire.defaultAudioSink)   list.push(Pipewire.defaultAudioSink)
            if (Pipewire.defaultAudioSource) list.push(Pipewire.defaultAudioSource)
            return list
        }
    }

    Process {
        id: pavucontrol
        command: ["pavucontrol"]
    }

    onVisible_Changed: {
        if (visible_) {
            anchor.updateAnchor()
            Qt.callLater(() => card.forceActiveFocus())
        }
    }

    // ── Inline components ─────────────────────────────────────────────────

    component VolumeSlider: Item {
        id: sliderRoot
        property var  audioNode: null
        property bool isOutput: true
        implicitHeight: 46

        readonly property var  audio: audioNode?.audio ?? null
        readonly property real vol:   audio?.volume ?? 0
        readonly property bool muted: audio?.muted ?? false

        function setVol(v) {
            if (!audio) return
            audio.volume = Math.max(0, Math.min(1.0, v))
            if (audio.volume > 0 && muted) audio.muted = false
        }

        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Left)  { setVol(vol - 0.05); event.accepted = true }
            else if (event.key === Qt.Key_Right) { setVol(vol + 0.05); event.accepted = true }
            else if (event.key === Qt.Key_Home)  { setVol(0);          event.accepted = true }
            else if (event.key === Qt.Key_End)   { setVol(1.0);        event.accepted = true }
            else if (event.key === Qt.Key_Space && audio) { audio.muted = !audio.muted; event.accepted = true }
        }

        Row {
            anchors { fill: parent; leftMargin: 4; rightMargin: 12 }
            spacing: 0

            Rectangle {
                id: muteBtn
                width: 36; height: 36
                radius: 18
                anchors.verticalCenter: parent.verticalCenter
                color: muteBtnHov.hovered
                    ? Qt.rgba(0.839, 0.282, 0.416, 0.08) : "transparent"

                HoverHandler { id: muteBtnHov }
                TapHandler   { onTapped: { if (sliderRoot.audio) sliderRoot.audio.muted = !sliderRoot.audio.muted } }

                Text {
                    anchors.centerIn: parent
                    text: sliderRoot.isOutput
                        ? (sliderRoot.muted  ? "󰝟"
                         : sliderRoot.vol === 0 ? "󰕿"
                         : sliderRoot.vol < 0.5  ? "󰖀" : "󰕾")
                        : (sliderRoot.muted ? "󰍭" : "󰍬")
                    color: sliderRoot.muted ? Lib.Palette.muted : Lib.Palette.secondary
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 }
                }
            }

            Item {
                height: parent.height
                width:  parent.width - muteBtn.width - valText.width

                Rectangle {
                    id: track
                    height: 6
                    width:  parent.width - 8
                    x: 4
                    anchors.verticalCenter: parent.verticalCenter
                    radius: 3
                    color: Lib.Palette.void_

                    Rectangle {
                        width: track.width * Math.min(sliderRoot.vol, 1.0)
                        height: parent.height
                        radius: parent.radius
                        color:  sliderRoot.muted ? Lib.Palette.line : Lib.Palette.crimson
                        Behavior on width { NumberAnimation { duration: 50 } }
                    }

                    Rectangle {
                        x: (track.width - 16) * Math.min(sliderRoot.vol, 1.0)
                        y: -5
                        width: 16; height: 16; radius: 8
                        color: sliderRoot.muted ? Lib.Palette.muted : Lib.Palette.bright
                    }

                    MouseArea {
                        anchors { fill: parent; topMargin: -10; bottomMargin: -10 }
                        onPressed: (mouse) => {
                            sliderRoot.forceActiveFocus()
                            sliderRoot.setVol(mouse.x / track.width)
                        }
                        onPositionChanged: (mouse) => {
                            if (pressed) sliderRoot.setVol(mouse.x / track.width)
                        }
                    }
                }
            }

            Text {
                id: valText
                width: 50
                anchors.verticalCenter: parent.verticalCenter
                text: sliderRoot.muted ? "Muted" : Math.round(sliderRoot.vol * 100) + "%"
                color: sliderRoot.muted ? Lib.Palette.muted : Lib.Palette.bright
                font { family: Lib.Palette.font; pixelSize: 12 }
                horizontalAlignment: Text.AlignRight
            }
        }
    }

    component SinkRow: Item {
        id: sinkRowRoot
        property var  node: null
        property bool isActive: false
        signal activated()
        implicitHeight: 46

        readonly property string deviceIcon: {
            if (!node) return "󰓃"
            const nm = (node.name ?? "").toLowerCase()
            if (nm.includes("bluez")) return "󰋋"
            const nick = (node.nickname ?? node.description ?? "").toLowerCase()
            if (nick.includes("hdmi") || nick.includes("display")) return "󰍹"
            return "󰓃"
        }
        readonly property string deviceHint: {
            if (!node) return ""
            if ((node.name ?? "").toLowerCase().includes("bluez")) return "Bluetooth"
            const nick = (node.nickname ?? node.description ?? "").toLowerCase()
            if (nick.includes("hdmi") || nick.includes("display")) return "HDMI"
            return "Built-in"
        }

        Rectangle {
            anchors { fill: parent; leftMargin: 4; rightMargin: 4 }
            radius: Lib.Palette.radiusSm
            color: sinkRowRoot.isActive
                ? Qt.rgba(0.839, 0.282, 0.416, 0.14)
                : (rowHov.hovered ? Qt.rgba(0.839, 0.282, 0.416, 0.08) : "transparent")
            border.color: sinkRowRoot.isActive
                ? Qt.rgba(0.839, 0.282, 0.416, 0.35) : "transparent"
            border.width: 1

            HoverHandler { id: rowHov }
            TapHandler   { onTapped: sinkRowRoot.activated() }

            RowLayout {
                anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                spacing: 12

                Rectangle {
                    Layout.preferredWidth: 30
                    Layout.preferredHeight: 30
                    radius: 6
                    color: sinkRowRoot.isActive ? Lib.Palette.crimson : Lib.Palette.void_
                    Text {
                        anchors.centerIn: parent
                        text:  sinkRowRoot.deviceIcon
                        color: sinkRowRoot.isActive ? Lib.Palette.void_ : Lib.Palette.secondary
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 15 }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    Text {
                        Layout.fillWidth: true
                        text:  sinkRowRoot.node?.nickname ?? sinkRowRoot.node?.description ?? sinkRowRoot.node?.name ?? "Unknown"
                        color: sinkRowRoot.isActive ? Lib.Palette.bright : Lib.Palette.secondary
                        font { family: Lib.Palette.font; pixelSize: 13 }
                        elide: Text.ElideRight
                    }
                    Text {
                        text:  sinkRowRoot.deviceHint
                        color: Lib.Palette.muted
                        font { family: Lib.Palette.font; pixelSize: 12 }
                    }
                }

                Text {
                    visible: sinkRowRoot.isActive
                    text:  "󰄬"
                    color: Lib.Palette.crimson
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 }
                }
            }
        }
    }

    // ── Main card ─────────────────────────────────────────────────────────

    Rectangle {
        id: card
        width:  root.implicitWidth - 2
        implicitHeight: mainCol.implicitHeight + 2
        x: 1; y: 1
        radius: 16
        color:  Lib.Palette.raised
        border.color: Lib.Palette.borderMid
        border.width: 1
        focus: true
        Keys.onEscapePressed: root.closePopup()

        Column {
            id: mainCol
            width: parent.width

            // Header
            Item {
                width: parent.width
                height: 44

                Text {
                    text: "Sound"
                    color: Lib.Palette.bright
                    font { family: Lib.Palette.font; pixelSize: 15; weight: Font.Medium }
                    anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
                }
                Rectangle {
                    width: 28; height: 28; radius: 14
                    color: settHov.hovered ? Qt.rgba(0.839, 0.282, 0.416, 0.08) : "transparent"
                    anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    HoverHandler { id: settHov }
                    TapHandler {
                        onTapped: {
                            root.closePopup()
                            pavucontrol.running = true
                        }
                    }
                    Text {
                        anchors.centerIn: parent
                        text:  "󰒓"
                        color: Lib.Palette.muted
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 }
                    }
                }

            }

            // Output label
            Item {
                width: parent.width
                height: 24
                Row {
                    anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                    spacing: 4
                    Text { text: "󰓃"; color: Lib.Palette.muted; font { family: "JetBrainsMono Nerd Font"; pixelSize: 15 } }
                    Text { text: "Output"; color: Lib.Palette.muted; font { family: Lib.Palette.font; pixelSize: 12 } }
                }
            }

            // Output slider
            VolumeSlider {
                width: parent.width
                audioNode: Pipewire.defaultAudioSink
                isOutput: true
            }

            // Output device list
            Repeater {
                model: Pipewire.nodes
                delegate: SinkRow {
                    required property var modelData
                    width:   parent.width
                    visible: modelData != null && modelData.properties["media.class"] === "Audio/Sink"
                    height:  visible ? implicitHeight : 0
                    node:     modelData
                    isActive: modelData === Pipewire.defaultAudioSink
                    onActivated: Pipewire.preferredDefaultAudioSink = modelData
                }
            }

            // Separator
            Item { width: parent.width; height: 4 }
            Rectangle {
                width: parent.width - 24
                height: 1
                x: 12
                color: Lib.Palette.line
            }

            // Input label
            Item {
                width: parent.width
                height: 24
                Row {
                    anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                    spacing: 4
                    Text { text: "󰍬"; color: Lib.Palette.muted; font { family: "JetBrainsMono Nerd Font"; pixelSize: 15 } }
                    Text { text: "Input"; color: Lib.Palette.muted; font { family: Lib.Palette.font; pixelSize: 12 } }
                }
            }

            // Input slider
            VolumeSlider {
                width: parent.width
                audioNode: Pipewire.defaultAudioSource
                isOutput: false
            }

            Item { width: parent.width; height: 8 }
        }
    }
}
