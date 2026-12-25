// macOS 27.3 Finder Get Info Preview disclosure section (InfoWindowPreviewView.nib, 266x161).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 266
    implicitHeight: 161
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool expanded: false
    property string sectionTitle: "Preview:"
    default property alias content: previewSlot.data
    signal toggled(bool expanded)

    // Header row with > disclosure chevron at (7, 3, 13x13)
    Item {
        x: 0
        y: 0
        width: parent.width
        height: 20

        Canvas {
            id: chevCanvas
            x: 7
            y: 3
            width: 13
            height: 13
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#808080" : "#bfbfbf"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (root.expanded) {
                    ctx.moveTo(3.0, 4.5)
                    ctx.lineTo(6.5, 8.2)
                    ctx.lineTo(10.0, 4.5)
                } else {
                    ctx.moveTo(4.5, 3.0)
                    ctx.lineTo(8.2, 6.5)
                    ctx.lineTo(4.5, 10.0)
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
            y: 2.5
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: root.sectionTitle
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#e3e2e2" : "#212121"
            renderType: Text.NativeRendering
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
        color: root.dark ? "#3f3d3d" : "#e5e5e5"
    }
}
