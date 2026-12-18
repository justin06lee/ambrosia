// macOS 26 Finder Get Info Preview disclosure section (InfoWindowPreviewView-view-266x161).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 266
    implicitHeight: 161
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool expanded: false
    property string sectionTitle: "Preview:"
    default property alias content: previewSlot.data
    signal toggled(bool expanded)

    // Header row with > disclosure chevron at x=11.5..16.5, y=5..13.5
    Item {
        x: 0
        y: 0
        width: parent.width
        height: 22

        Canvas {
            id: chevCanvas
            x: 9
            y: 3
            width: 10
            height: 13
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#808080" : "#bfbfbf"
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (root.expanded) {
                    ctx.moveTo(1.5, 4.5)
                    ctx.lineTo(5.0, 8.2)
                    ctx.lineTo(8.5, 4.5)
                } else {
                    ctx.moveTo(3.2, 2.8)
                    ctx.lineTo(6.8, 6.3)
                    ctx.lineTo(3.2, 9.8)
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
            y: 3
            text: root.sectionTitle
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

    Item {
        id: previewSlot
        visible: root.expanded
        x: 12
        y: 24
        width: parent.width - 24
        height: parent.height - 32
    }

    // Bottom 1pt hairline divider at y=159.5
    Rectangle {
        x: 0
        y: 159.5
        width: parent.width
        height: 1
        color: root.dark ? "#393939" : "#dddddd"
    }
}
