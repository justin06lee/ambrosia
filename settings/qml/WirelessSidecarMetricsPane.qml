import QtQuick
import Ambrosia

// Wireless Diagnostics sidecar live telemetry metrics pane (macOS 27.3 WDSidecarGraph, 600x717).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string txLatencyLabel: root.matchNib ? "<Tx Latency>" : "Tx Latency"
    property string txFailuresLabel: root.matchNib ? "<Tx Failures>" : "Tx Failures"
    property string maxBurstLabel: root.matchNib ? "<Max Burst Size>" : "Max Burst Size"
    property string peerRssiLabel: root.matchNib ? "<Peer RSSI>" : "Peer RSSI"
    property string channelCcaLabel: root.matchNib ? "<Channel CCA>" : "Channel CCA"
    property string channelSequence: root.matchNib ? "<Channel Sequence>" : "149 (80 MHz)"

    signal collectLogsRequested()

    implicitWidth: 600
    implicitHeight: 717
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color badgeBg: root.dark ? "#1e1e1e" : "#ffffff"
    readonly property color dimpleColor: root.dark ? "#3a3939" : "#e5e5e5"
    readonly property color ctrlBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component MetricBadge: Rectangle {
        property string label: ""
        height: 11
        color: root.badgeBg

        Text {
            x: 2
            anchors.verticalCenter: parent.verticalCenter
            text: parent.label
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 9
        }
    }

    // 5 telemetry plot badges
    MetricBadge { x: 512.5; y: 24;    width: 63.5; label: root.txLatencyLabel }
    MetricBadge { x: 513.0; y: 133;   width: 63.0; label: root.txFailuresLabel }
    MetricBadge { x: 495.0; y: 240.5; width: 81.0; label: root.maxBurstLabel }
    MetricBadge { x: 517.0; y: 349;   width: 59.0; label: root.peerRssiLabel }
    MetricBadge { x: 502.5; y: 507;   width: 73.5; label: root.channelCcaLabel }

    // 4 NSSplitView divider dimples
    Repeater {
        model: [122.0, 229.5, 338.0, 496.0]
        delegate: Rectangle {
            x: 297.5
            y: modelData
            width: 5
            height: 5
            radius: 2.5
            color: root.dimpleColor
        }
    }

    // Bottom channel sequence & log collection bar
    Text {
        x: 20
        y: 677
        text: "Ch Seq:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    Text {
        x: 78.5
        y: 677
        text: root.channelSequence
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 480.5
        y: 673
        width: 99.5
        height: 24
        radius: 6
        color: root.ctrlBg

        Text {
            anchors.centerIn: parent
            text: "Collect Logs"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.collectLogsRequested()
        }
    }
}
