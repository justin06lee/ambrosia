import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate ScreenSharing.framework/SSNotificationOverlayViewController.nib (200x200).
Item {
    id: root
    implicitWidth: 200
    implicitHeight: 200
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string labelText: "Notification Label"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#919191" : "#feffff"
    readonly property color inkLabel: dark ? "#e9e8e8" : "#404040"

    onDarkChanged: glyphCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: root.cardFill
    }

    // Original Ambrosia clipboard/device + circular share arrow HUD glyph (96x96).
    Canvas {
        id: glyphCanvas
        x: 52; y: 42; width: 96; height: 96
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Back rounded tablet/clipboard silhouette
            ctx.fillStyle = "#000000"
            ctx.beginPath()
            ctx.roundedRect(13, 12, 50, 58, 7, 7)
            ctx.fill()
            // Top slot cutout
            ctx.fillStyle = root.cardFill
            ctx.beginPath()
            ctx.roundedRect(28, 18, 20, 4.5, 2.2, 2.2)
            ctx.fill()
            // Cutout ring around circular badge
            ctx.beginPath()
            ctx.arc(57, 59, 25.5, 0, Math.PI * 2)
            ctx.fill()
            // Black circular share badge
            ctx.fillStyle = "#000000"
            ctx.beginPath()
            ctx.arc(57, 59, 22.5, 0, Math.PI * 2)
            ctx.fill()
            // Curved forward share arrow cutout
            ctx.fillStyle = root.cardFill
            ctx.beginPath()
            ctx.moveTo(44, 68)
            ctx.quadraticCurveTo(44, 54, 57, 54)
            ctx.lineTo(57, 46.5)
            ctx.lineTo(69.5, 57.5)
            ctx.lineTo(57, 68.5)
            ctx.lineTo(57, 61)
            ctx.quadraticCurveTo(50, 61, 44, 68)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 14; y: 146; width: 172; height: 34
        text: root.labelText
        color: root.inkLabel
        font.family: Theme.uiFont
        font.pixelSize: 18
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignTop
    }
}
