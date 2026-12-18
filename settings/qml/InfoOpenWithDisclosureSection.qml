// macOS 26 Finder Get Info Open With disclosure section (InfoWindowOpenWithView-view-265x109).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 265
    implicitHeight: 99
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool expanded: false
    property string headingText: "Open with:"
    signal toggled(bool expanded)

    Item {
        id: headerRow
        x: 0
        y: 0
        width: root.width
        height: 22

        Canvas {
            id: chevCanvas
            x: 10
            y: 5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#ffffff" : "#000000"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (root.expanded) {
                    ctx.moveTo(1.5, 3.5)
                    ctx.lineTo(5.0, 7.2)
                    ctx.lineTo(8.5, 3.5)
                } else {
                    ctx.moveTo(2.5, 2.0)
                    ctx.lineTo(6.0, 5.5)
                    ctx.lineTo(2.5, 9.0)
                }
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chevCanvas.requestPaint() }
                function onExpandedChanged() { chevCanvas.requestPaint() }
            }
        }

        Text {
            x: 22
            y: 3.5
            text: root.headingText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Bold
            color: root.dark ? "#ffffff" : "#000000"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.expanded = !root.expanded
                root.toggled(root.expanded)
            }
        }
    }

    // Bottom separator hairline: y=97.5, h=1
    Rectangle {
        x: 0
        y: 97.5
        width: root.width
        height: 1
        color: root.dark ? "#393939" : "#dddddd"
    }
}
