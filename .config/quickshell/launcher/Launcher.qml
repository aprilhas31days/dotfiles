import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import "../lib" as Lib

PanelWindow {
    id: root

    function toggle() { shown = !shown; if (shown) searchInput.forceActiveFocus() }
    function close()  { shown = false; query = "" }

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    focusable: shown
    color: "transparent"
    visible: shown

    property bool   shown:    false
    property string query:    ""
    property int    mode:     0
    property int    selected: 0

    readonly property var modeNames: ["Apps", "Files", "Run"]
    readonly property var entries: DesktopEntries.applications.values?.filter(e =>
        query === "" || e.name.toLowerCase().includes(query.toLowerCase())
    ) ?? []

    property real scaleVal: shown ? 1.0 : 0.97
    Behavior on scaleVal { NumberAnimation { duration: shown ? 200 : 150; easing.type: shown ? Easing.OutCubic : Easing.InCubic } }

    Rectangle {
        id: overlay
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.35)
        TapHandler { onTapped: root.close() }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -40
        width: 470
        implicitHeight: inputRow.height + 8 + listView.height + 48
        radius: 16
        color: Lib.Palette.raised
        border.color: Lib.Palette.borderMid
        border.width: 1
        transform: Scale { origin.x: card.width/2; origin.y: card.height/2; xScale: root.scaleVal; yScale: root.scaleVal }

        Rectangle {
            id: inputRow
            anchors { top: parent.top; left: parent.left; right: parent.right; margins: 12 }
            height: 44; radius: 11; color: Lib.Palette.void_

            RowLayout {
                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                spacing: 10

                Text { text: "⌕"; color: Lib.Palette.muted; font.pixelSize: 18 }

                TextInput {
                    id: searchInput
                    Layout.fillWidth: true
                    text: root.query
                    color: Lib.Palette.bright
                    font { family: Lib.Palette.font; pixelSize: 14 }
                    onTextChanged: { root.query = text; root.selected = 0 }

                    Keys.onPressed: (event) => {
                        if (event.key === Qt.Key_Escape) { root.close(); event.accepted = true }
                        if (event.key === Qt.Key_Return) { root.launch(root.entries[root.selected]); event.accepted = true }
                        if (event.key === Qt.Key_Down)   { root.selected = Math.min(root.selected + 1, root.entries.length - 1); event.accepted = true }
                        if (event.key === Qt.Key_Up)     { root.selected = Math.max(root.selected - 1, 0); event.accepted = true }
                        if (event.key === Qt.Key_Tab)    { root.mode = (root.mode + 1) % root.modeNames.length; event.accepted = true }
                    }

                    Text {
                        anchors.fill: parent
                        text: "Search apps"; color: Lib.Palette.muted
                        font: parent.font; visible: parent.text === ""
                    }
                }

                Row {
                    spacing: 4
                    Repeater {
                        model: root.modeNames
                        Rectangle {
                            required property int index
                            required property string modelData
                            radius: 7
                            implicitWidth: lbl.implicitWidth + 16; height: 22
                            color: root.mode === index ? Qt.rgba(Lib.Palette.crimson.r, Lib.Palette.crimson.g, Lib.Palette.crimson.b, 0.16) : "transparent"
                            Text { id: lbl; anchors.centerIn: parent; text: modelData; color: root.mode === index ? Lib.Palette.crimsonText : Lib.Palette.muted; font { family: Lib.Palette.font; pixelSize: 11 } }
                            TapHandler { onTapped: { root.mode = index; root.selected = 0 } }
                        }
                    }
                }
            }
        }

        ListView {
            id: listView
            anchors { top: inputRow.bottom; topMargin: 8; left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 12 }
            height: Math.min(contentHeight, 280)
            clip: true
            model: root.entries
            currentIndex: root.selected

            delegate: Rectangle {
                required property var modelData
                required property int index
                readonly property bool sel: index === root.selected

                width: listView.width; height: 46; radius: 10
                color: sel ? Qt.rgba(Lib.Palette.crimson.r, Lib.Palette.crimson.g, Lib.Palette.crimson.b, 0.14) : "transparent"
                border.color: sel ? Lib.Palette.borderMid : "transparent"; border.width: 1

                RowLayout {
                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                    spacing: 12

                    Rectangle {
                        width: 30; height: 30; radius: 8; color: Lib.Palette.void_
                        IconImage {
                            anchors.centerIn: parent
                            source: Quickshell.iconPath(modelData.icon ?? "")
                            implicitSize: 18
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text {
                            text: modelData.name ?? ""
                            color: sel ? Lib.Palette.bright : Lib.Palette.secondary
                            font.family: Lib.Palette.font
                            font.pixelSize: 13
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: modelData.comment ?? ""
                            color: Lib.Palette.muted
                            font.family: Lib.Palette.font
                            font.pixelSize: 11
                            visible: text !== ""
                        }
                    }
                }

                TapHandler { onTapped: root.launch(modelData) }
            }
        }

        Row {
            anchors { bottom: parent.bottom; left: parent.left; margins: 16 }
            anchors.bottomMargin: 10; spacing: 14
            Repeater {
                model: ["↑↓ move", "↵ open", "Tab mode", "Esc close"]
                Text { required property string modelData; text: modelData; color: Lib.Palette.muted; font { family: Lib.Palette.font; pixelSize: 11 } }
            }
        }
    }

    function launch(entry) {
        if (!entry) return
        close()
        entry.execute()
    }
}
