import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate GameCenterUI.framework/GKLoadingCell_OSX.nib (400x88).
Item {
    id: root
    implicitWidth: 400
    implicitHeight: 88
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property bool spinning: true

    readonly property color bgColor: dark ? "#242222" : "#ffffff"

    onDarkChanged: spinnerCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Canvas {
        id: spinnerCanvas
        x: 192; y: 36; width: 16; height: 16
        visible: root.spinning
        property int phase: 0

        Timer {
            interval: 90
            running: root.spinning && !root.matchNib
            repeat: true
            onTriggered: {
                spinnerCanvas.phase = (spinnerCanvas.phase + 1) % 8
                spinnerCanvas.requestPaint()
            }
        }

        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var darkPalette = ["#7d7b7b", "#2d2b2b", "#333131", "#3b3939", "#464444", "#545252", "#626060", "#706e6e"]
            var lightPalette = ["#8b8b8b", "#f4f4f4", "#eaeaea", "#dcdcdc", "#cdcdcd", "#bdbdbd", "#acacac", "#9b9b9b"]
            var pal = root.dark ? darkPalette : lightPalette
            ctx.lineWidth = 1.8
            ctx.lineCap = "round"
            for (var i = 0; i < 8; i++) {
                var a = -Math.PI / 2 + i * Math.PI / 4
                var idx = (i - phase + 8) % 8
                ctx.strokeStyle = pal[idx]
                ctx.beginPath()
                ctx.moveTo(8 + Math.cos(a) * 3.4, 8 + Math.sin(a) * 3.4)
                ctx.lineTo(8 + Math.cos(a) * 6.8, 8 + Math.sin(a) * 6.8)
                ctx.stroke()
            }
        }
    }
}
