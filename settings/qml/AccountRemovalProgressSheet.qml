// AccountRemovalProgressSheet.qml — macOS 27.3 iCloud Account Removal progress sheet
// Nib: DeauthorizationKit.framework/AccountRemovalView-view-480x104 (480x104)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: root.dark ? "#242222" : "#ffffff"

    property string statusText: "Removing iCloud accounts..."
    property int phase: 0

    readonly property color labelInk: root.dark ? "#fbfbfb" : "#050505"

    Canvas {
        id: acctSpin
        x: 92; y: 44; width: 16; height: 16
        property bool dk: root.dark
        onDkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var darkCols = ["#5c5c5c", "#252525", "#2d2d2d", "#353535", "#3d3d3d", "#454545", "#4d4d4d", "#545454"]
            var lightCols = ["#b2b2b2", "#eeeeee", "#e6e6e6", "#dddddd", "#d4d4d4", "#cccccc", "#c3c3c3", "#bbbbbb"]
            var cols = dk ? darkCols : lightCols
            ctx.lineWidth = 1.75
            ctx.lineCap = "round"
            var cx = 8, cy = 8
            for (var i = 0; i < 8; i++) {
                var a = -Math.PI / 2 + i * Math.PI / 4
                var idx = (i - root.phase + 8) % 8
                ctx.strokeStyle = cols[idx]
                ctx.beginPath()
                ctx.moveTo(cx + 4.0 * Math.cos(a), cy + 4.0 * Math.sin(a))
                ctx.lineTo(cx + 6.9 * Math.cos(a), cy + 6.9 * Math.sin(a))
                ctx.stroke()
            }
        }
        Connections { target: root; function onDarkChanged() { acctSpin.requestPaint() } }
    }

    Text {
        x: 117; y: 44; height: 16
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelInk
        verticalAlignment: Text.AlignVCenter
    }
}
