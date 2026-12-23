// ThemeChangeProgressSheet.qml — macOS 27.3 PhotoPrintProduct Changing Theme progress sheet
// Nib: PhotoPrintProduct.framework/KHProjectUpdateWindowController (320x72)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 320
    implicitHeight: 72
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string statusText: "Changing Theme..."
    property int phase: 0

    readonly property color labelInk: dark ? "#fafafa" : "#060606"

    onDarkChanged: themeSpin.requestPaint()

    Canvas {
        id: themeSpin
        x: 20; y: 20; width: 32; height: 32
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var darkCols = ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
            var lightCols = ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
            var cols = root.dark ? darkCols : lightCols
            ctx.lineWidth = 3.5
            ctx.lineCap = "round"
            var cx = 16, cy = 16
            for (var i = 0; i < 8; i++) {
                var a = -Math.PI / 2 + i * Math.PI / 4
                var idx = (i - root.phase + 8) % 8
                ctx.strokeStyle = cols[idx]
                ctx.beginPath()
                ctx.moveTo(cx + 8.0 * Math.cos(a), cy + 8.0 * Math.sin(a))
                ctx.lineTo(cx + 14.0 * Math.cos(a), cy + 14.0 * Math.sin(a))
                ctx.stroke()
            }
        }
    }

    Text {
        x: 60; y: 28; height: 16
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
}
