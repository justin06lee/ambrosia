// Share Sheet Include Location Row (macOS 27.3 Social.framework/SLXShareLocationController, 292x20)
// 292x20 pt Share extension location inclusion toggle with location arrow glyph.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 292
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool includeLocation: false
    property string labelText: "Include Location"

    signal toggled(bool included)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color fgColor: dark ? "#d2d2d2" : "#3f3f3f"
    readonly property color arrowFill: dark ? "#1a1a1a" : "#d4d4d4"
    readonly property color arrowStroke: dark ? "#9a9a9a" : "#929292"

    onDarkChanged: locCanvas.requestPaint()
    onIncludeLocationChanged: locCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Canvas {
        id: locCanvas
        x: 0; y: 0; width: 22; height: 20
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.moveTo(2.0, 10.5)
            ctx.lineTo(14.5, 4.0)
            ctx.lineTo(8.5, 16.5)
            ctx.lineTo(8.2, 10.8)
            ctx.closePath()
            ctx.fillStyle = root.includeLocation ? "#0a84ff" : root.arrowFill
            ctx.fill()
            ctx.strokeStyle = root.includeLocation ? "#0a84ff" : root.arrowStroke
            ctx.lineWidth = 0.85
            ctx.stroke()
        }
    }

    Text {
        x: 18
        y: 4
        text: root.labelText
        color: root.fgColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        renderType: Text.QtRendering
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.includeLocation = !root.includeLocation
            root.toggled(root.includeLocation)
        }
    }
}
