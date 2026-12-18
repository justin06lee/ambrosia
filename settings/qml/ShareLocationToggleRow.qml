// Share Sheet Include Location Row (macOS 26 SLXShareLocationController-view-292x20)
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

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color fgColor: dark ? "#d1d1d1" : "#3d3d3d"
    readonly property color arrowFill: dark ? "#181818" : "#cfcfcf"
    readonly property color arrowStroke: dark ? "#9a9a9a" : "#8b8b8b"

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
        x: 24
        y: 4
        text: root.labelText
        color: root.fgColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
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
