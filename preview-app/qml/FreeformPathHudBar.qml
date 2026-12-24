import QtQuick
import Ambrosia

// Freeform Path Editing HUD Bar (CRLMacPathHUDWindow.nib, 408x50).
// Pixel-matched against macOS 27.3 Golden Gate Freeform.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 408
    implicitHeight: 50
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string message: "Multiline Label"

    signal closed()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color closeFill: dk ? "#9c9b9b" : "#7f7f7f"
    readonly property color closePressed: dk ? "#b6b5b5" : "#646464"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Circular close button (x=15, y=17, 14x14 matching x_px=30..57 y_px=34..61)
    Rectangle {
        x: 15
        y: 17
        width: 14
        height: 14
        radius: 7
        color: closeMa.pressed ? root.closePressed : root.closeFill

        Canvas {
            id: closeGlyph
            anchors.fill: parent
            property bool dark: root.dk
            onDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#242222" : "#ffffff"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(4.3, 4.3); ctx.lineTo(9.7, 9.7)
                ctx.moveTo(9.7, 4.3); ctx.lineTo(4.3, 9.7)
                ctx.stroke()
            }
        }

        MouseArea {
            id: closeMa
            anchors.fill: parent
            onClicked: root.closed()
        }
    }

    Text {
        x: 43
        y: 15
        width: 358
        height: 17
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.WordWrap
        renderType: Text.NativeRendering
    }
}
