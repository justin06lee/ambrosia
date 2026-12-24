// macOS 27.3 UniversalAccess Security Warning Details disclosure row — pixel-matched to
// UniversalAccess universalAccessAuthWarn.app/SecurityWarning (467x25) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 467
    implicitHeight: 25
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property bool expanded: false
    property string title: "Details"

    signal toggled(bool expanded)

    onDkChanged: chevCanvas.requestPaint()
    onExpandedChanged: chevCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Canvas {
        id: chevCanvas
        x: 2
        y: 12
        width: 11
        height: 12
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.dk ? "#808080" : "#bfbfbf"
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            if (root.expanded) {
                ctx.moveTo(2.0, 4.0)
                ctx.lineTo(5.5, 7.6)
                ctx.lineTo(9.0, 4.0)
            } else {
                ctx.moveTo(3.2, 2.7)
                ctx.lineTo(6.8, 6.3)
                ctx.lineTo(3.2, 9.9)
            }
            ctx.stroke()
        }
    }

    Text {
        x: 21.5
        y: 10.5
        text: root.title
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 12 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            root.expanded = !root.expanded
            root.toggled(root.expanded)
        }
    }
}
