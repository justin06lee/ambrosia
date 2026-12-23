import QtQuick
import Ambrosia 1.0

// Wireless Diagnostics live signal/SNR/TxRate graph pane matched to macOS 27.3
// Wireless Diagnostics.app/WDSignalGraph.nib (600x371).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string txRateLabel: "866 Mbps"
    property string snrLabel: "34 dB"
    property string signalLabel: "-56 dBm"
    property var txSamples: []
    property var snrSamples: []
    property var signalSamples: []

    implicitWidth: 600
    implicitHeight: 371
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color badgeBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color badgeInk: dark ? "#dddddd" : "#272727"
    readonly property color handleColor: dark ? "#3a3939" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    component GraphSection: Item {
        property string metricText: ""
        property real badgeX: 520
        property real badgeW: 50
        property var samples: []
        property color lineColor: "#0a84ff"

        x: 20
        width: 560

        Canvas {
            anchors.fill: parent
            visible: !root.matchNib && parent.samples.length > 1
            property var pts: parent.samples
            property color strokeCol: parent.lineColor
            onPtsChanged: requestPaint()
            onStrokeColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                if (!pts || pts.length < 2) return
                ctx.strokeStyle = strokeCol
                ctx.lineWidth = 1.5
                ctx.beginPath()
                for (var i = 0; i < pts.length; i++) {
                    var px = (i / (pts.length - 1)) * width
                    var py = height - Math.max(0, Math.min(1, pts[i])) * (height - 8) - 4
                    if (i === 0) ctx.moveTo(px, py)
                    else ctx.lineTo(px, py)
                }
                ctx.stroke()
            }
        }

        Rectangle {
            x: parent.badgeX - 20
            y: 4
            width: parent.badgeW
            height: 11
            color: root.badgeBg

            Text {
                anchors.fill: parent
                text: parent.parent.metricText
                font.family: Theme.uiFont
                font.pixelSize: 9
                color: root.badgeInk
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Pane 1: Tx Rate (y=20, h=96)
    GraphSection {
        y: 20
        height: 96
        badgeX: 527.5
        badgeW: 48.5
        metricText: root.matchNib ? "<Tx Rate>" : root.txRateLabel
        samples: root.txSamples
        lineColor: "#30d158"
    }

    // NSSplitView dimple handle 1 (y=117.5..123.5)
    Rectangle {
        x: 297
        y: 117.5
        width: 6
        height: 6
        radius: 3
        color: root.handleColor
    }

    // Pane 2: SNR (y=125, h=106)
    GraphSection {
        y: 125
        height: 106
        badgeX: 541.5
        badgeW: 34.5
        metricText: root.matchNib ? "<SNR>" : root.snrLabel
        samples: root.snrSamples
        lineColor: "#0a84ff"
    }

    // NSSplitView dimple handle 2 (y=233.5..239.5)
    Rectangle {
        x: 297
        y: 233.5
        width: 6
        height: 6
        radius: 3
        color: root.handleColor
    }

    // Pane 3: Signal (y=241, h=110)
    GraphSection {
        y: 241
        height: 110
        badgeX: 533.0
        badgeW: 43.0
        metricText: root.matchNib ? "<Signal>" : root.signalLabel
        samples: root.signalSamples
        lineColor: "#ff9f0a"
    }
}
