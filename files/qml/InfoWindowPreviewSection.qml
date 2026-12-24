import QtQuick
import Ambrosia

// Finder Get Info Preview Section (Finder.app/InfoWindowPreviewView.nib, 266x161).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 266
    implicitHeight: 161
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color chevronColor: dk ? "#909090" : "#757575"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Canvas {
        x: 7
        y: 3
        width: 13
        height: 13
        property color ink: root.chevronColor
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = ink
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(4.6, 3.0)
            ctx.lineTo(8.4, 6.5)
            ctx.lineTo(4.6, 10.0)
            ctx.stroke()
        }
    }

    Text {
        x: 22
        y: 2.5
        height: 14
        text: "Preview:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.variableAxes: ({ "opsz": 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    // Preview content host (16, 24, 234x128)
    Item {
        id: previewHost
        x: 16
        y: 24
        width: 234
        height: 128
    }

    Rectangle {
        x: 0
        y: 159.5
        width: 266
        height: 1
        color: root.ruleColor
    }
}
