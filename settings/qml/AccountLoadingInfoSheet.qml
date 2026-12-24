// macOS 27.3 Apple Account Info loading sheet (AppleIDInfoSheet-win-500x251).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 500
    implicitHeight: 251
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool spinning: false
    property int phase: 0
    signal okClicked()

    Timer {
        interval: 85
        repeat: true
        running: root.spinning
        onTriggered: {
            root.phase = (root.phase + 1) % 8
            spinnerCanvas.requestPaint()
        }
    }

    // 32x32 large 8-spoke NSProgressIndicator at x=234..266, y=93..125
    Canvas {
        id: spinnerCanvas
        x: 232
        y: 91
        width: 36
        height: 36
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var darkPal = ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
            var lightPal = ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
            var pal = root.dark ? darkPal : lightPal
            ctx.lineWidth = 3.6
            ctx.lineCap = "round"
            var cx = 18.0
            var cy = 18.0
            for (var k = 0; k < 8; k++) {
                var ang = -Math.PI / 2 + k * Math.PI / 4
                var idx = (k - root.phase + 8) % 8
                ctx.strokeStyle = pal[idx]
                ctx.beginPath()
                ctx.moveTo(cx + 8.0 * Math.cos(ang), cy + 8.0 * Math.sin(ang))
                ctx.lineTo(cx + 14.0 * Math.cos(ang), cy + 14.0 * Math.sin(ang))
                ctx.stroke()
            }
        }
        Connections {
            target: root
            function onDarkChanged() { spinnerCanvas.requestPaint() }
        }
    }

    // OK push button: x=419..480 (w=61), y=217..241 (h=24), r=6
    Rectangle {
        id: okBtn
        x: 419
        y: 217
        width: 61
        height: 24
        radius: 6
        color: okMa.pressed
            ? (root.dark ? "#4a4949" : "#dfdfdf")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.okClicked()
        }
    }
}
