// App/file/run launcher — replaces rofi
// Scales up from 97% on open; selected row highlighted with 14% Crimson wash.
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import ".."

PanelWindow {
    id: root
    property bool visible_: false

    function open()  { visible_ = true;  searchInput.forceActiveFocus() }
    function close() { visible_ = false; query = "" }
    function toggle() { visible_ ? close() : open() }

    WlLayerSurface.layer:          WlLayerSurface.Layer.Overlay
    WlLayerSurface.keyboardFocus:  WlLayerSurface.KeyboardFocus.Exclusive
    WlLayerSurface.anchors:        WlLayerSurface.Anchors.None

    width:  screen.width
    height: screen.height
    color:  "transparent"
    visible: visible_

    // ── State ─────────────────────────────────────────────
    property string query:    ""
    property int    mode:     0     // 0=Apps 1=Files 2=Run
    property int    selected: 0
    readonly property var modeNames: ["Apps", "Files", "Run"]

    // Scale-up entrance
    property real scaleVal: visible_ ? 1.0 : 0.97
    Behavior on scaleVal { NumberAnimation { duration: visible_ ? 200 : 150; easing.type: visible_ ? Easing.OutCubic : Easing.InCubic } }

    // ── Dim background ────────────────────────────────────
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.35)
        TapHandler { onTapped: root.close() }
    }

    // ── Card ──────────────────────────────────────────────
    Rectangle {
        id: card
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -40

        width:   470
        height:  inputRow.height + 8 + resultList.contentHeight + 48
        radius:  16
        color:   Palette.raised
        border.color: Palette.borderMid
        border.width: 1
        transform: Scale { origin.x: card.width/2; origin.y: card.height/2; xScale: root.scaleVal; yScale: root.scaleVal }

        // ── Search input ──────────────────────────────────
        Rectangle {
            id: inputRow
            anchors { top: parent.top; left: parent.left; right: parent.right; margins: 12 }
            height: 44
            radius: 11
            color:  Palette.void_

            RowLayout {
                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                spacing: 10

                Image {
                    source:     "image://icon/system-search-symbolic"
                    sourceSize: Qt.size(16, 16)
                    fillMode:   Image.PreserveAspectFit
                    opacity:    0.6
                }

                TextInput {
                    id: searchInput
                    Layout.fillWidth: true
                    text:        root.query
                    color:       Palette.bright
                    font { family: Palette.font; pixelSize: 14 }
                    onTextChanged: { root.query = text; root.selected = 0 }

                    Text {
                        anchors.fill: parent
                        text:    "Search apps"
                        color:   Palette.muted
                        font:    parent.font
                        visible: parent.text === ""
                    }
                }

                // Mode chips
                RowLayout {
                    spacing: 4
                    Repeater {
                        model: root.modeNames
                        delegate: Rectangle {
                            required property int   index
                            required property string modelData
                            radius: 7
                            implicitWidth:  modeLabel.implicitWidth + 16
                            implicitHeight: 22
                            color: root.mode === index
                                   ? Qt.rgba(Palette.crimson.r, Palette.crimson.g, Palette.crimson.b, 0.16)
                                   : "transparent"
                            Text {
                                id: modeLabel
                                anchors.centerIn: parent
                                text:  modelData
                                color: root.mode === index ? Palette.crimsonText : Palette.muted
                                font { family: Palette.font; pixelSize: 11 }
                            }
                            TapHandler { onTapped: { root.mode = index; root.selected = 0 } }
                        }
                    }
                }
            }
        }

        // ── Results ───────────────────────────────────────
        ListView {
            id: resultList
            anchors { top: inputRow.bottom; topMargin: 8; left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12 }
            height: Math.min(contentHeight, 280)
            clip:   true
            model:  AppSearch.results(root.query, root.mode)
            currentIndex: root.selected

            delegate: Rectangle {
                required property var  modelData
                required property int  index
                readonly property bool sel: index === root.selected

                width:   resultList.width
                height:  46
                radius:  10
                color:   sel ? Qt.rgba(Palette.crimson.r, Palette.crimson.g, Palette.crimson.b, 0.14) : "transparent"
                border.color: sel ? Palette.borderMid : "transparent"
                border.width: 1

                RowLayout {
                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                    spacing: 12

                    Rectangle {
                        width: 30; height: 30; radius: 8
                        color: Palette.void_

                        Image {
                            anchors.centerIn: parent
                            source:     modelData.icon ? "image://icon/" + modelData.icon : ""
                            sourceSize: Qt.size(18, 18)
                            fillMode:   Image.PreserveAspectFit
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        Text {
                            text:  modelData.name
                            color: sel ? Palette.bright : Palette.secondary
                            font { family: Palette.font; pixelSize: 13 }
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text:    modelData.description ?? ""
                            color:   Palette.muted
                            font { family: Palette.font; pixelSize: 11 }
                            visible: text !== ""
                        }
                    }

                    Text {
                        text:    "↵"
                        color:   Palette.crimsonText
                        font { family: Palette.font; pixelSize: 11 }
                        visible: sel
                        // border hint
                        Rectangle {
                            anchors.fill:    parent
                            anchors.margins: -3
                            color:           "transparent"
                            border.color:    Palette.borderMid
                            border.width:    1
                            radius:          6
                            z: -1
                        }
                    }
                }

                TapHandler { onTapped: root.launch(modelData) }
            }
        }

        // ── Footer hints ──────────────────────────────────
        Row {
            anchors { bottom: parent.bottom; left: parent.left; margins: 16 }
            anchors.bottomMargin: 10
            spacing: 14
            Repeater {
                model: ["↑↓ move", "↵ open", "Tab mode", "Esc close"]
                Text { required property string modelData; text: modelData; color: Palette.muted; font { family: Palette.font; pixelSize: 11 } }
            }
        }
    }

    // ── Keyboard navigation ───────────────────────────────
    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Escape)   { root.close(); event.accepted = true }
        if (event.key === Qt.Key_Return)   { root.launch(resultList.currentItem?.modelData); event.accepted = true }
        if (event.key === Qt.Key_Down)     { root.selected = Math.min(root.selected + 1, (resultList.count || 1) - 1); event.accepted = true }
        if (event.key === Qt.Key_Up)       { root.selected = Math.max(root.selected - 1, 0); event.accepted = true }
        if (event.key === Qt.Key_Tab)      { root.mode = (root.mode + 1) % root.modeNames.length; event.accepted = true }
    }

    function launch(item) {
        if (!item) return
        root.close()
        Process.launch(item.exec)
    }
}
