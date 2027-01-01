// macOS 27.3 Printer Queue Creation Progress bar (PKQueueCreation-view-415x55).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true
    implicitWidth: 415
    implicitHeight: 55
    width: implicitWidth
    height: implicitHeight
    color: embedded ? "transparent" : (dark ? "#1e1e1e" : "#f6f6f6")

    property bool dark: Theme.dark
    property bool embedded: false
    property string statusText: qsTr("Progress")
    property bool spinning: false
    property int phase: 0
    signal cancelClicked()

    Timer {
        interval: 85
        repeat: true
        running: root.spinning
        onTriggered: {
            root.phase = (root.phase + 1) % 8
            spinnerCanvas.requestPaint()
        }
    }

    // 16x16 8-spoke NSProgressIndicator at x=20..36, y=20..36
    Canvas {
        id: spinnerCanvas
        anchors.left: parent.left
        anchors.leftMargin: 19
        y: 19
        width: 18
        height: 18
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var darkPal = ["#605f5f", "#2c2a2a", "#333131", "#3a3838", "#424040", "#4a4848", "#525050", "#595858"]
            var lightPal = ["#b9b9b9", "#f6f6f6", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c1c1c1"]
            var pal = root.dark ? darkPal : lightPal
            ctx.lineWidth = 2.0
            ctx.lineCap = "round"
            var cx = 9.0
            var cy = 9.0
            for (var k = 0; k < 8; k++) {
                var ang = -Math.PI / 2 + k * Math.PI / 4
                var idx = (k - root.phase + 8) % 8
                ctx.strokeStyle = pal[idx]
                ctx.beginPath()
                ctx.moveTo(cx + 4.0 * Math.cos(ang), cy + 4.0 * Math.sin(ang))
                ctx.lineTo(cx + 7.0 * Math.cos(ang), cy + 7.0 * Math.sin(ang))
                ctx.stroke()
            }
        }
        Connections {
            target: root
            function onDarkChanged() { spinnerCanvas.requestPaint() }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.leftMargin: 44
        y: 21
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ opsz: 12 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    // Circular stop button at x=379.5..391.5, y=21.5..33.5 (12x12)
    Canvas {
        id: stopCanvas
        anchors.left: parent.left
        anchors.leftMargin: 378
        y: 20
        width: 15
        height: 15
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var cx = 7.5
            var cy = 7.5
            ctx.fillStyle = stopMa.pressed
                ? (root.dark ? "#aeaeae" : "#666666")
                : (root.dark ? "#9c9b9b" : "#7f7f7f")
            ctx.beginPath()
            ctx.arc(cx, cy, 6.0, 0, Math.PI * 2)
            ctx.fill()

            ctx.strokeStyle = root.dark ? "#1e1e1e" : "#f6f6f6"
            ctx.lineWidth = 1.5
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(cx - 2.3, cy - 2.3)
            ctx.lineTo(cx + 2.3, cy + 2.3)
            ctx.moveTo(cx + 2.3, cy - 2.3)
            ctx.lineTo(cx - 2.3, cy + 2.3)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { stopCanvas.requestPaint() }
        }
        MouseArea {
            id: stopMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressedChanged: stopCanvas.requestPaint()
            onClicked: root.cancelClicked()
        }
    }
}
