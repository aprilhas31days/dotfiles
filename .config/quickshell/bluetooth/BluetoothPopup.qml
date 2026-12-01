import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import "../lib" as Lib

PopupWindow {
    id: root

    // ── Public API ───────────────────────────────────────────────
    property bool visible_: false
    property Item anchorItem: null

    readonly property string barIcon:
        !btPowered    ? "󰂲" :
        btDiscovering ? "󰂰" :
        btDevices.some(d => d.connected) ? "󰂱" : "󰂯"

    readonly property bool btOn: btPowered

    function toggle()       { visible_ = !visible_ }
    function closePopup()   { visible_ = false }

    // ── BT state ─────────────────────────────────────────────────
    property bool   btPowered:    false
    property bool   btDiscovering: false
    property var    btDevices:    []
    property string busyMac:      ""
    property string busyWord:     ""
    property string failMac:      ""
    property int    selectedIdx:  0

    readonly property var connectedDevs: btDevices ? btDevices.filter(d =>  d.connected)              : []
    readonly property var pairedDevs:    btDevices ? btDevices.filter(d =>  d.paired && !d.connected) : []
    readonly property var nearbyDevs:    btDevices ? btDevices.filter(d => !d.paired)                  : []
    readonly property var allDevs:       connectedDevs.concat(pairedDevs).concat(nearbyDevs)

    // ── Window ───────────────────────────────────────────────────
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
    color:  "transparent"
    visible: visible_

    HyprlandFocusGrab {
        windows: [root]
        active: visible_
        onCleared: root.closePopup()
    }

    onVisible_Changed: {
        if (visible_) {
            anchor.updateAnchor()
            Qt.callLater(() => card.forceActiveFocus())
            if (!statusProc.running) statusProc.running = true
        } else {
            if (btDiscovering) stopScan()
        }
    }

    // ── Polling ──────────────────────────────────────────────────
    readonly property string _script: Qt.resolvedUrl("bt-status.sh").toString().slice(7)

    Process {
        id: statusProc
        command: ["sh", root._script]
        stdout: StdioCollector { onStreamFinished: root.parseStatus(text) }
    }

    Timer {
        interval: root.visible_ ? 2500 : 10000
        running: true; repeat: true; triggeredOnStart: true
        onTriggered: { if (!statusProc.running) statusProc.running = true }
    }

    // ── Action process ───────────────────────────────────────────
    Process {
        id: actionProc
        stdout: StdioCollector { onStreamFinished: root.handleActionResult(text) }
    }

    // ── Scan processes ───────────────────────────────────────────
    Process { id: scanOnProc;  command: ["bluetoothctl", "scan", "on"] }
    Process {
        id: scanOffProc; command: ["bluetoothctl", "scan", "off"]
        stdout: StdioCollector { onStreamFinished: { if (!statusProc.running) statusProc.running = true } }
    }
    Timer { id: scanTimer; interval: 10000; onTriggered: root.stopScan() }

    // ── Logic ────────────────────────────────────────────────────
    function parseStatus(text) {
        if (!text || !text.trim()) return
        const lines = text.trim().split('\n')
        let newPowered = false, newDisc = false, newDevs = []
        for (const line of lines) {
            if (line.startsWith('A ')) {
                const p = line.slice(2).trim().split(/\s+/)
                newPowered = p[0] === 'yes'
                newDisc    = p[1] === 'yes'
            } else if (line.startsWith('D ')) {
                const f = line.slice(2).split('|')
                if (f.length >= 5) {
                    const bat = parseInt(f[4])
                    newDevs.push({
                        mac:       f[0].trim(),
                        name:      f[1].trim() || f[0].trim(),
                        connected: f[2].trim() === 'yes',
                        paired:    f[3].trim() === 'yes',
                        battery:   isNaN(bat) || bat < 0 ? -1 : bat,
                        icon:      (f[5] ?? '').trim()
                    })
                }
            }
        }
        btPowered    = newPowered
        if (newDisc) btDiscovering = true
        // Merge: keep busy device's current connected state to avoid flicker
        btDevices = newDevs.map(nd => {
            if (busyMac === nd.mac) {
                const ex = btDevices.find(d => d.mac === nd.mac)
                if (ex) return Object.assign({}, nd, {connected: ex.connected})
            }
            return nd
        })
        const len = allDevs.length
        if (selectedIdx >= len && len > 0) selectedIdx = len - 1
    }

    function handleActionResult(text) {
        const mac  = busyMac
        busyMac    = ""
        const lo   = text.toLowerCase()
        if (!lo.includes("successful") && (lo.includes("failed") || lo.includes("error"))) {
            failMac = mac
        } else {
            failMac = ""
        }
        if (!statusProc.running) statusProc.running = true
    }

    function activate() {
        const devs = allDevs
        if (devs.length === 0 || busyMac !== "") return
        const d = devs[Math.min(selectedIdx, devs.length - 1)]
        if (!d) return
        if (d.connected && failMac !== d.mac) {
            btDevices = btDevices.map(x => x.mac === d.mac ? Object.assign({}, x, {connected: false}) : x)
            actionProc.command = ["bluetoothctl", "disconnect", d.mac]
            actionProc.running = true
            return
        }
        failMac  = ""
        busyMac  = d.mac
        busyWord = d.paired ? "Connecting…" : "Pairing…"
        actionProc.command = d.paired
            ? ["bluetoothctl", "connect", d.mac]
            : ["bluetoothctl", "pair",    d.mac]
        actionProc.running = true
    }

    function togglePower() {
        const on = !btPowered
        btPowered = on
        if (!on) {
            busyMac = ""; failMac = ""; btDiscovering = false
            scanOnProc.running = false; scanTimer.stop()
            btDevices = []
        }
        actionProc.command = ["bluetoothctl", "power", on ? "on" : "off"]
        actionProc.running = true
    }

    function startScan() {
        if (btDiscovering || !btPowered) return
        btDiscovering = true
        scanOnProc.running = true
        scanTimer.restart()
        if (!statusProc.running) statusProc.running = true
    }

    function stopScan() {
        scanOnProc.running = false
        scanTimer.stop()
        btDiscovering = false
        scanOffProc.running = true
    }

    function devIcon(icon) {
        const ic = (icon || "").toLowerCase()
        if (ic.includes("headphone") || ic.includes("headset")) return "󰋋"
        if (ic.includes("keyboard"))  return "󰌌"
        if (ic.includes("mouse"))     return "󰍽"
        if (ic.includes("phone") || ic.includes("mobile")) return "󰄜"
        if (ic.includes("speaker"))   return "󰓃"
        if (ic.includes("computer") || ic.includes("laptop")) return "󰌢"
        if (ic.includes("gaming"))    return "󰊗"
        return "󰂯"
    }

    function batIcon(pct) {
        if (pct >= 95) return "󰁹"
        if (pct >= 70) return "󰂁"
        if (pct >= 50) return "󰁿"
        if (pct >= 30) return "󰁽"
        if (pct >= 15) return "󰁻"
        return "󰂃"
    }

    function batColor(pct) {
        if (pct < 15) return Lib.Palette.red
        if (pct < 30) return Lib.Palette.amber
        return Lib.Palette.bright
    }

    // ── Device row component ─────────────────────────────────────
    Component {
        id: btRowDelegate

        Rectangle {
            required property var modelData
            required property int index

            readonly property int  flatIdx: root.allDevs.findIndex(d => d.mac === modelData.mac)
            readonly property bool isSel:   root.selectedIdx === flatIdx
            readonly property bool isBusy:  root.busyMac === modelData.mac
            readonly property bool isFail:  root.failMac === modelData.mac
            readonly property string hint:
                isBusy ? root.busyWord :
                isFail ? "Couldn't connect. Try again" :
                modelData.connected ? "Connected" :
                modelData.paired    ? "Not connected" : "Ready to pair"

            Layout.fillWidth: true
            implicitHeight: 46
            radius: 10
            color: isSel ? Qt.rgba(0.839, 0.282, 0.416, 0.14) : "transparent"
            border.color: isSel ? Qt.rgba(0.839, 0.282, 0.416, 0.35) : "transparent"
            border.width: 1

            RowLayout {
                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                spacing: 12

                // Tile
                Rectangle {
                    width: 30; height: 30; radius: 6
                    color: modelData.connected ? Lib.Palette.crimson : Lib.Palette.void_
                    Behavior on color { ColorAnimation { duration: 150 } }

                    Text {
                        anchors.centerIn: parent
                        text: isBusy ? "󰑓" : root.devIcon(modelData.icon)
                        color: modelData.connected ? Lib.Palette.void_ :
                               isSel ? Lib.Palette.crimson : Lib.Palette.secondary
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }

                        RotationAnimator on rotation {
                            from: 0; to: 360; duration: 1000
                            loops: Animation.Infinite
                            running: isBusy
                        }
                    }
                }

                // Name + hint
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 1
                    Text {
                        Layout.fillWidth: true
                        text: modelData.name
                        color: (isSel || modelData.connected) ? Lib.Palette.bright : Lib.Palette.secondary
                        font { family: Lib.Palette.font; pixelSize: 13 }
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        text: hint
                        color: isFail ? Lib.Palette.red : Lib.Palette.muted
                        font { family: Lib.Palette.font; pixelSize: 12 }
                        elide: Text.ElideRight
                    }
                }

                // Trailing: error
                Text {
                    visible: isFail
                    text: "󰅚"; color: Lib.Palette.red
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 }
                }

                // Trailing: battery (connected + battery known)
                RowLayout {
                    visible: !isFail && modelData.connected && modelData.battery >= 0
                    spacing: 2
                    Text {
                        text: root.batIcon(modelData.battery)
                        color: root.batColor(modelData.battery)
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 }
                    }
                    Text {
                        text: modelData.battery + "%"
                        color: root.batColor(modelData.battery)
                        font { family: Lib.Palette.font; pixelSize: 12 }
                    }
                }

                // Trailing: check (connected, no battery)
                Text {
                    visible: !isFail && modelData.connected && modelData.battery < 0
                    text: "󰄬"; color: Lib.Palette.crimson
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 }
                }
            }

            HoverHandler { id: rowHov }
            Rectangle {
                anchors.fill: parent; radius: 10
                color: Qt.rgba(0.839, 0.282, 0.416, rowHov.hovered && !isSel ? 0.08 : 0)
                Behavior on color { ColorAnimation { duration: 100 } }
            }

            TapHandler {
                onTapped: {
                    root.selectedIdx = flatIdx
                    root.activate()
                }
            }
        }
    }

    // ── Card ─────────────────────────────────────────────────────
    Rectangle {
        id: card
        anchors.fill: parent
        implicitHeight: mainCol.implicitHeight + 24
        radius: 16
        color:  Lib.Palette.raised
        border { color: Lib.Palette.borderMid; width: 1 }
        focus: true

        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Escape) {
                if (root.busyMac !== "")  { root.busyMac = ""; event.accepted = true }
                else if (root.btDiscovering) { root.stopScan(); event.accepted = true }
                else                      { root.closePopup(); event.accepted = true }
            } else if (event.key === Qt.Key_Down) {
                root.selectedIdx = Math.min(root.selectedIdx + 1, root.allDevs.length - 1)
                event.accepted = true
            } else if (event.key === Qt.Key_Up) {
                root.selectedIdx = Math.max(root.selectedIdx - 1, 0)
                event.accepted = true
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                root.activate(); event.accepted = true
            } else if (event.key === Qt.Key_Space) {
                root.togglePower(); event.accepted = true
            }
        }

        ColumnLayout {
            id: mainCol
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
            spacing: 0

            // ── Header ──────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                implicitHeight: 36

                Text {
                    Layout.leftMargin: 4
                    text:  "Bluetooth"
                    color: Lib.Palette.bright
                    font { family: Lib.Palette.font; pixelSize: 15; weight: Font.Medium }
                }

                Item { Layout.fillWidth: true }

                // Scan button
                Rectangle {
                    visible: root.btPowered
                    width: 28; height: 28; radius: 14
                    color: "transparent"

                    Text {
                        anchors.centerIn: parent
                        text:  "󰂰"
                        color: root.btDiscovering ? Lib.Palette.crimson : Lib.Palette.secondary
                        font { family: "JetBrainsMono Nerd Font"; pixelSize: 16 }
                    }

                    HoverHandler { id: scanHov }
                    Rectangle {
                        anchors.fill: parent; radius: 14
                        color: Lib.Palette.crimson
                        opacity: scanHov.hovered ? 0.12 : 0
                        Behavior on opacity { NumberAnimation { duration: 120 } }
                    }

                    TapHandler { onTapped: root.btDiscovering ? root.stopScan() : root.startScan() }
                }

                // On/off toggle switch
                Rectangle {
                    id: sw
                    Layout.leftMargin: 4
                    width: 40; height: 24; radius: 12
                    color: root.btPowered ? Lib.Palette.crimson : Lib.Palette.void_
                    border { color: root.btPowered ? Lib.Palette.crimson : Lib.Palette.muted; width: 1 }
                    Behavior on color       { ColorAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    Rectangle {
                        width: 16; height: 16; radius: 8
                        anchors.verticalCenter: parent.verticalCenter
                        x: root.btPowered ? 20 : 4
                        color: root.btPowered ? Lib.Palette.void_ : Lib.Palette.muted
                        Behavior on x     { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 150 } }
                    }

                    TapHandler { onTapped: root.togglePower() }
                }
            }

            // ── BT off ──────────────────────────────────────────
            Item {
                visible: !root.btPowered
                Layout.fillWidth: true; Layout.topMargin: 10; Layout.bottomMargin: 10
                implicitHeight: btOffCol.implicitHeight
                Column {
                    id: btOffCol
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 4
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: "󰂲"; color: Lib.Palette.muted; font { family: "JetBrainsMono Nerd Font"; pixelSize: 28 } }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Bluetooth is off"; color: Lib.Palette.secondary; font { family: Lib.Palette.font; pixelSize: 13 } }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Turn it on to connect devices"; color: Lib.Palette.muted; font { family: Lib.Palette.font; pixelSize: 12 } }
                }
            }

            // ── No devices (BT on but nothing paired) ───────────
            ColumnLayout {
                visible: root.btPowered && root.allDevs.length === 0 && !root.btDiscovering
                Layout.fillWidth: true; Layout.topMargin: 10; Layout.bottomMargin: 6
                spacing: 4
                Text { Layout.alignment: Qt.AlignHCenter; text: "󰐢"; color: Lib.Palette.muted; font { family: "JetBrainsMono Nerd Font"; pixelSize: 28 } }
                Text { Layout.alignment: Qt.AlignHCenter; text: "No devices yet"; color: Lib.Palette.secondary; font { family: Lib.Palette.font; pixelSize: 13 } }
                Text { Layout.alignment: Qt.AlignHCenter; text: "Put a device in pairing mode, then scan"; color: Lib.Palette.muted; font { family: Lib.Palette.font; pixelSize: 12 } }

                Rectangle {
                    Layout.alignment: Qt.AlignHCenter; Layout.topMargin: 10; Layout.bottomMargin: 2
                    height: 34; implicitWidth: empScanRow.implicitWidth + 24
                    radius: 10; color: Lib.Palette.crimson

                    HoverHandler { id: empScanHov }
                    Rectangle { anchors.fill: parent; radius: 10; color: Lib.Palette.bright; opacity: empScanHov.hovered ? 0.08 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }

                    RowLayout {
                        id: empScanRow; anchors.centerIn: parent; spacing: 6
                        Text { text: "󰂰"; color: Lib.Palette.void_; font { family: "JetBrainsMono Nerd Font"; pixelSize: 14 } }
                        Text { text: "Scan for devices"; color: Lib.Palette.void_; font { family: Lib.Palette.font; pixelSize: 13; weight: Font.Medium } }
                    }

                    TapHandler { onTapped: root.startScan() }
                }
            }

            // ── Connected section ────────────────────────────────
            Text {
                visible: root.btPowered && root.connectedDevs.length > 0
                Layout.fillWidth: true; Layout.topMargin: 8; Layout.leftMargin: 4; Layout.bottomMargin: 2
                text: "Connected"; color: Lib.Palette.muted; font { family: Lib.Palette.font; pixelSize: 12 }
            }
            Repeater { model: root.connectedDevs; delegate: btRowDelegate }

            // ── Paired section ───────────────────────────────────
            Text {
                visible: root.btPowered && root.pairedDevs.length > 0
                Layout.fillWidth: true; Layout.topMargin: 6; Layout.leftMargin: 4; Layout.bottomMargin: 2
                text: "Paired"; color: Lib.Palette.muted; font { family: Lib.Palette.font; pixelSize: 12 }
            }
            Repeater { model: root.pairedDevs; delegate: btRowDelegate }

            // ── Nearby section ───────────────────────────────────
            RowLayout {
                visible: root.btPowered && (root.btDiscovering || root.nearbyDevs.length > 0)
                Layout.fillWidth: true; Layout.topMargin: 6; Layout.leftMargin: 4; Layout.bottomMargin: 2
                spacing: 4
                Text {
                    visible: root.btDiscovering
                    text: "󰂰"; color: Lib.Palette.muted
                    font { family: "JetBrainsMono Nerd Font"; pixelSize: 13 }
                }
                Text {
                    text: root.btDiscovering ? "Scanning…" : "Nearby"
                    color: Lib.Palette.muted; font { family: Lib.Palette.font; pixelSize: 12 }
                }
            }
            Repeater { model: root.nearbyDevs; delegate: btRowDelegate }
        }
    }

}
