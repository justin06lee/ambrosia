// macOS 26 Look Up Searching progress indicator — pixel-matched to
// LookupViewService_LookupViewService_Searching-view-140x56 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 140
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool spinning: false
    property int step: 0

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property var darkSpokes: ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
    readonly property var lightSpokes: ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Timer {
        interval: 90
        running: root.spinning
        repeat: true
        onTriggered: {
            root.step = (root.step + 1) % 8
            lookSpinner.requestPaint()
        }
    }

    // 16x16 macOS 26 8-spoke spinning progress indicator (22.5,20 16x16)
    Canvas {
        id: lookSpinner
        x: 22.5
        y: 20
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var cols = root.dark ? root.darkSpokes : root.lightSpokes
            var cx = 8.0, cy = 8.0
            ctx.lineWidth = 2.0
            ctx.lineCap = "round"
            for (var k = 0; k < 8; k++) {
                var ang = -Math.PI / 2 + k * Math.PI / 4
                var colIdx = (k - root.step + 8) % 8
                ctx.strokeStyle = cols[colIdx]
                ctx.beginPath()
                ctx.moveTo(cx + 3.8 * Math.cos(ang), cy + 3.8 * Math.sin(ang))
                ctx.lineTo(cx + 6.9 * Math.cos(ang), cy + 6.9 * Math.sin(ang))
                ctx.stroke()
            }
        }
        Connections {
            target: root
            function onDarkChanged() { lookSpinner.requestPaint() }
        }
    }

    Text {
        x: 46.5
        y: 20
        width: 75
        height: 16
        text: "Searching…"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }
}
