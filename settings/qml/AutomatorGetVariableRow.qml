// macOS 27.3 Golden Gate Automator Get Value of Variable picker row — pixel-matched to
// GetValueofVariable main.nib (294x37) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 294
    implicitHeight: 37
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var variables: []
    property int currentIndex: -1

    signal variableSelected(int index, string name)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        y: 10.5
        text: "Variable:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 65
        y: 8
        width: 220
        height: 20
        radius: 5
        color: ma.pressed
            ? (root.dk ? "#474646" : "#e2e2e2")
            : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            x: 10
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            text: (root.currentIndex >= 0 && root.currentIndex < root.variables.length)
                ? String(root.variables[root.currentIndex])
                : ""
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e5e5e5" : "#303030"
            elide: Text.ElideRight
            renderType: Text.QtRendering
        }

        Canvas {
            id: chev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#d8d8d8" : "#303030"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.1)
                ctx.lineTo(5.0, 1.3)
                ctx.lineTo(7.8, 4.1)
                ctx.moveTo(2.2, 6.9)
                ctx.lineTo(5.0, 9.7)
                ctx.lineTo(7.8, 6.9)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDkChanged() { chev.requestPaint() }
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: {
                if (root.variables.length > 0) {
                    root.currentIndex = (root.currentIndex + 1) % root.variables.length
                    root.variableSelected(root.currentIndex, String(root.variables[root.currentIndex]))
                }
            }
        }
    }
}
