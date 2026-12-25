// macOS 27.3 Golden Gate Look Up Searching progress indicator — pixel-matched to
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

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property var darkSpokes: ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
    readonly property var lightSpokes: ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]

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

    // 16x16 macOS 27.3 8-spoke spinning progress indicator (22.5,20 16x16)
    Canvas {
        id: lookSpinner
        x: 22.5
        y: 20
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cols = root.dark ? root.darkSpokes : root.lightSpokes
            var cx = 8.0, cy = 8.0
            ctx.lineWidth = 1.8
            ctx.lineCap = "round"
            for (var k = 0; k < 8; k++) {
                var ang = -Math.PI / 2 + k * Math.PI / 4
                var colIdx = (k - root.step + 8) % 8
                ctx.strokeStyle = cols[colIdx]
                ctx.beginPath()
                ctx.moveTo(cx + 4.4 * Math.cos(ang), cy + 4.4 * Math.sin(ang))
                ctx.lineTo(cx + 7.1 * Math.cos(ang), cy + 7.1 * Math.sin(ang))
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
        y: 19.5
        width: 75
        height: 16
        text: "Searching\u2026"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
}
