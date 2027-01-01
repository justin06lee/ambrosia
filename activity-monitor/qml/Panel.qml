import QtQuick
import Ambrosia
import ActivityMonitor
import "monitor.mjs" as Monitor

// Under the table: a rule, and a box in three panes that says how the
// whole computer stands on the tab in view, as a Mac's does: the
// processor's shares and load, memory and its pressure, the energy all
// processes take, the disks' traffic and the network's. The disks' and the
// network's graphs draw either counts or bytes (a click on the graph's
// name chooses), and the numbers the graph draws take its colors.
Item {
    id: panel
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    function localizeBatteryTime(raw) {
        const s = String(raw ?? "");
        if (s === "Fully Charged") return qsTr("Fully Charged");
        if (s === "Charging") return qsTr("Charging");
        if (s === "Calculating…") return qsTr("Calculating…");
        const m = /^(.+) until full$/.exec(s);
        if (m) return qsTr("%1 until full").arg(m[1]);
        return s;
    }
    function localizeBytes(n) {
        const raw = Monitor.bytes(n);
        if (raw === "1 byte") return qsTr("1 byte");
        const m = /^(\d+) bytes$/.exec(raw);
        if (m) return qsTr("%1 bytes").arg(m[1]);
        return raw;
    }

    required property var window
    readonly property var stats: window.stats
    readonly property string tabKey: window.tabKey
    // Where the box's two inner rules stand, measured on each tab.
    readonly property var cuts: ({ cpu: [197.5, 381.5], memory: [193.5, 385.5], energy: [197.5, 381.5], disk: [190.5, 388.5], network: [195.5, 393.5] })[tabKey] ?? [197.5, 381.5]

    height: Look.panel + 1
    Accessible.role: Accessible.Pane
    Accessible.name: qsTr("%1 summary").arg(panel.tabKey)

    Rectangle {
        width: parent.width
        height: 1
        color: Look.boxRule
    }

    component Pane: Item {
        property int place: 0
        x: place === 0 ? 0 : panel.cuts[place - 1] + 1
        width: (place === 2 ? box.width : panel.cuts[place]) - x
        height: box.height
    }
    // A graph under its name; a name with a choice opens it on a click.
    component GraphPane: Pane {
        id: pane
        property string title
        property var choices: []
        property string choice
        property alias history: drawing.history
        property alias kind: drawing.kind
        property alias most: drawing.most
        property alias up: drawing.up
        property alias down: drawing.down
        property alias fillUp: drawing.fillUp
        signal chosen(string value)

        Rectangle {
            visible: heading.activeFocus && heading.focusReason === Qt.TabFocusReason && pane.choices.length > 0
            anchors.fill: heading
            anchors.margins: -3
            radius: 4
            color: "transparent"
            border.width: 2
            border.color: Theme.accent.bg
        }
        Row {
            id: heading
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.horizontalCenterOffset: -1.25
            y: 11.25 - height / 2
            spacing: 16
            activeFocusOnTab: pane.choices.length > 0
            Accessible.role: pane.choices.length > 0 ? Accessible.PopupMenu : Accessible.StaticText
            Accessible.name: pane.title
            Keys.onPressed: (event) => {
                if (pane.choices.length > 0 && (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Down)) {
                    chooser.openUnder(heading);
                    event.accepted = true;
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: pane.title
                font.family: Theme.uiFont
                font.pixelSize: 9
                font.weight: 700
                font.letterSpacing: 0
                font.variableAxes: Theme.axesFor(9)
                color: pane.choices.length > 0 ? Look.statText : Look.graphTitle
                renderType: Text.NativeRendering
            }
            Glyph {
                visible: pane.choices.length > 0
                anchors.verticalCenter: parent.verticalCenter
                name: "chevronUpDown"
                size: 10
                weight: 2.6
                color: Look.graphTitle
            }
        }
        MouseArea {
            anchors.fill: heading
            anchors.margins: -5
            enabled: pane.choices.length > 0
            onPressed: chooser.openUnder(heading)
        }
        PopupMenu {
            id: chooser
            items: pane.choices
            current: pane.choice
            onChosen: (value) => pane.chosen(value)
            onClosed: panel.window.takeKeys()
        }
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 12.5
            y: 23
            height: 1
            color: Look.boxRule
        }
        Graph {
            id: drawing
            anchors.left: parent.left
            anchors.leftMargin: 3
            anchors.right: parent.right
            anchors.rightMargin: 3
            y: 26
            height: parent.height - y - 2.5
        }
    }

    Rectangle {
        id: box
        x: Math.round((parent.width - width) / 2)
        y: 1 + Look.boxTop
        width: panel.tabKey === "network" ? Look.boxWidth + 10 : Look.boxWidth
        height: Look.box
        radius: 4
        color: Look.boxFill
        border.width: 1
        border.color: Look.boxRule

        Repeater {
            model: panel.cuts
            Rectangle {
                required property real modelData
                x: modelData
                width: 1
                height: box.height
                color: Look.boxRule
            }
        }

        // CPU.
        Pane {
            visible: panel.tabKey === "cpu"
            place: 0
            StatRows {
                anchors.fill: parent
                ruled: 2
                rows: [
                    { label: qsTr("System:"), value: Monitor.percent(panel.stats.cpu.system, 2) + "%", color: Look.red },
                    { label: qsTr("User:"), value: Monitor.percent(panel.stats.cpu.user, 2) + "%", color: Look.blue },
                    { label: qsTr("Idle:"), value: Monitor.percent(panel.stats.cpu.idle, 2) + "%" },
                ]
            }
        }
        GraphPane {
            visible: panel.tabKey === "cpu"
            place: 1
            title: qsTr("CPU LOAD")
            kind: "stack"
            most: 100
            history: panel.stats.cpuHistory
        }
        Pane {
            visible: panel.tabKey === "cpu"
            place: 2
            StatRows {
                anchors.fill: parent
                ruled: 2
                rows: [
                    { label: qsTr("Threads:"), value: Monitor.count(panel.stats.threads) },
                    { label: qsTr("Processes:"), value: Monitor.count(panel.stats.count) },
                ]
            }
        }

        // Memory.
        GraphPane {
            visible: panel.tabKey === "memory"
            place: 0
            title: qsTr("MEMORY PRESSURE")
            kind: "area"
            most: 1
            up: panel.stats.memory.level === "critical" ? Look.red : panel.stats.memory.level === "warning" ? Look.yellow : Look.green
            fillUp: panel.stats.memory.level === "critical" ? Qt.rgba(Look.red.r, Look.red.g, Look.red.b, 0.36)
                : panel.stats.memory.level === "warning" ? Qt.rgba(Look.yellow.r, Look.yellow.g, Look.yellow.b, 0.36)
                : Look.greenFill
            history: panel.stats.memoryHistory
        }
        Pane {
            visible: panel.tabKey === "memory"
            place: 1
            StatRows {
                anchors.fill: parent
                ruled: 3
                rows: [
                    { label: qsTr("Physical Memory:"), value: panel.localizeBytes(panel.stats.memory.physical), bold: true },
                    { label: qsTr("Memory Used:"), value: panel.localizeBytes(panel.stats.memory.used) },
                    { label: qsTr("Cached Files:"), value: panel.localizeBytes(panel.stats.memory.cached) },
                    { label: qsTr("Swap Used:"), value: panel.localizeBytes(panel.stats.memory.swapUsed) },
                ]
            }
        }
        Pane {
            visible: panel.tabKey === "memory"
            place: 2
            StatRows {
                anchors.fill: parent
                first: 27.5
                pitch: 18
                leftPad: 12.5
                rightPad: 13
                rows: [
                    { label: qsTr("App Memory:"), value: panel.localizeBytes(panel.stats.memory.app) },
                    { label: qsTr("Wired Memory:"), value: panel.localizeBytes(panel.stats.memory.wired) },
                    { label: qsTr("Compressed:"), value: panel.localizeBytes(panel.stats.memory.compressed) },
                ]
            }
        }
        // The three are what Memory Used is made of: the rule between the
        // panes points at that row (macOS 27.3: 14 pt tall, 7.5 pt left tip).
        Canvas {
            id: memoryCaret
            visible: panel.tabKey === "memory"
            x: panel.cuts[1] - 8
            y: 27
            width: 10
            height: 16
            property color fillCol: Look.boxFill
            property color ruleCol: Look.boxRule
            onFillColChanged: requestPaint()
            onRuleColChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.beginPath();
                ctx.moveTo(9.5, 0.5);
                ctx.lineTo(0.5, 8);
                ctx.lineTo(9.5, 15.5);
                ctx.closePath();
                ctx.fillStyle = fillCol;
                ctx.fill();
                ctx.beginPath();
                ctx.moveTo(8.5, 1);
                ctx.lineTo(0.5, 8);
                ctx.lineTo(8.5, 15);
                ctx.lineWidth = 1;
                ctx.strokeStyle = ruleCol;
                ctx.stroke();
            }
        }

        // Energy.
        GraphPane {
            visible: panel.tabKey === "energy"
            place: 0
            title: qsTr("ENERGY IMPACT")
            kind: "area"
            most: Monitor.ceiling(panel.stats.energyHistory, 20)
            history: panel.stats.energyHistory
        }
        GraphPane {
            visible: panel.tabKey === "energy"
            place: 1
            title: panel.stats.battery.present ? qsTr("BATTERY LEVEL") : qsTr("POWER SOURCE")
            kind: "area"
            most: 100
            up: panel.stats.battery.present && panel.stats.battery.percent <= 15 && panel.stats.battery.status === "Discharging"
                ? Look.red
                : panel.stats.battery.present && panel.stats.battery.percent <= 30 && panel.stats.battery.status === "Discharging"
                ? Look.yellow
                : Look.green
            history: panel.stats.batteryHistory
        }
        Pane {
            visible: panel.tabKey === "energy"
            place: 2
            StatRows {
                anchors.fill: parent
                ruled: 3
                leftPad: 13
                rightPad: 13
                rows: [
                    { label: qsTr("Remaining Charge:"), value: panel.stats.battery.present ? (Math.round(panel.stats.battery.percent) + "%") : qsTr("No Battery") },
                    { label: qsTr("Time Remaining:"), value: panel.localizeBatteryTime(Monitor.formatBatteryTime(panel.stats.battery.minutesRemaining, panel.stats.battery.status, panel.stats.battery.present, panel.stats.battery.acOnline)) },
                    { label: qsTr("Power Draw:"), value: Monitor.formatWatts(panel.stats.battery.watts) },
                    { label: qsTr("Power Source:"), value: panel.stats.battery.acOnline ? qsTr("AC Power") : qsTr("Battery") },
                ]
            }
        }

        // Disk.
        Pane {
            visible: panel.tabKey === "disk"
            place: 0
            StatRows {
                anchors.fill: parent
                ruled: 3
                readonly property bool drawn: panel.window.diskGraph === "io"
                rows: [
                    { label: qsTr("Reads in:"), value: Monitor.count(panel.stats.now.reads) },
                    { label: qsTr("Writes out:"), value: Monitor.count(panel.stats.now.writes) },
                    { label: qsTr("Reads in/sec:"), value: Monitor.count(panel.stats.rates.reads), color: drawn ? Look.blue : Look.statText },
                    { label: qsTr("Writes out/sec:"), value: Monitor.count(panel.stats.rates.writes), color: drawn ? Look.red : Look.statText },
                ]
            }
        }
        GraphPane {
            visible: panel.tabKey === "disk"
            place: 1
            title: panel.window.diskGraph === "io" ? qsTr("IO") : qsTr("DATA")
            choices: [{ text: qsTr("IO"), value: "io" }, { text: qsTr("Data"), value: "data" }]
            choice: panel.window.diskGraph
            onChosen: (value) => panel.window.diskGraph = value
            kind: "mirror"
            history: panel.window.diskGraph === "io" ? panel.stats.ioHistory : panel.stats.diskDataHistory
            most: Monitor.ceiling(history, panel.window.diskGraph === "io" ? 50 : 1024 * 1024)
        }
        Pane {
            visible: panel.tabKey === "disk"
            place: 2
            StatRows {
                anchors.fill: parent
                ruled: 3
                leftPad: 13
                rightPad: 13
                readonly property bool drawn: panel.window.diskGraph === "data"
                rows: [
                    { label: qsTr("Data read:"), value: panel.localizeBytes(panel.stats.now.readBytes) },
                    { label: qsTr("Data written:"), value: panel.localizeBytes(panel.stats.now.writtenBytes) },
                    { label: qsTr("Data read/sec:"), value: panel.localizeBytes(panel.stats.rates.readBytes), color: drawn ? Look.blue : Look.statText },
                    { label: qsTr("Data written/sec:"), value: panel.localizeBytes(panel.stats.rates.writtenBytes), color: drawn ? Look.red : Look.statText },
                ]
            }
        }

        // Network.
        Pane {
            visible: panel.tabKey === "network"
            place: 0
            StatRows {
                anchors.fill: parent
                ruled: 3
                readonly property bool drawn: panel.window.networkGraph === "packets"
                rows: [
                    { label: qsTr("Packets in:"), value: Monitor.count(panel.stats.now.packetsIn) },
                    { label: qsTr("Packets out:"), value: Monitor.count(panel.stats.now.packetsOut) },
                    { label: qsTr("Packets in/sec:"), value: Monitor.count(panel.stats.rates.packetsIn), color: drawn ? Look.blue : Look.statText },
                    { label: qsTr("Packets out/sec:"), value: Monitor.count(panel.stats.rates.packetsOut), color: drawn ? Look.red : Look.statText },
                ]
            }
        }
        GraphPane {
            visible: panel.tabKey === "network"
            place: 1
            title: panel.window.networkGraph === "packets" ? qsTr("PACKETS") : qsTr("DATA")
            choices: [{ text: qsTr("Packets"), value: "packets" }, { text: qsTr("Data"), value: "data" }]
            choice: panel.window.networkGraph
            onChosen: (value) => panel.window.networkGraph = value
            kind: "mirror"
            history: panel.window.networkGraph === "packets" ? panel.stats.packetsHistory : panel.stats.networkDataHistory
            most: Monitor.ceiling(history, panel.window.networkGraph === "packets" ? 20 : 20 * 1024)
        }
        Pane {
            visible: panel.tabKey === "network"
            place: 2
            StatRows {
                anchors.fill: parent
                ruled: 3
                leftPad: 13
                rightPad: 13
                readonly property bool drawn: panel.window.networkGraph === "data"
                rows: [
                    { label: qsTr("Data received:"), value: panel.localizeBytes(panel.stats.now.bytesIn) },
                    { label: qsTr("Data sent:"), value: panel.localizeBytes(panel.stats.now.bytesOut) },
                    { label: qsTr("Download:"), value: Monitor.bitRate(panel.stats.rates.bytesIn), color: drawn ? Look.blue : Look.statText },
                    { label: qsTr("Upload:"), value: Monitor.bitRate(panel.stats.rates.bytesOut), color: drawn ? Look.red : Look.statText },
                ]
            }
        }
    }
}
