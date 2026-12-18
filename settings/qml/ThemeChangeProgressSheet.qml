// ThemeChangeProgressSheet.qml — macOS 26 PhotoPrintProduct Changing Theme progress sheet
// Nib: PhotoPrintProduct.framework/KHProjectUpdateWindowController-win-320x72 (320x72)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 320
    implicitHeight: 72
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string statusText: "Changing Theme..."
    property int phase: 0

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"

    Canvas {
        id: themeSpin
        x: 20; y: 20; width: 32; height: 32
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var darkCols = ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
            var lightCols = ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
            var cols = Theme.dark ? darkCols : lightCols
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
        Connections { target: Theme; function onDarkChanged() { themeSpin.requestPaint() } }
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
