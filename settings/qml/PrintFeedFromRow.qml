// macOS 26 Print Media & Quality Feed From row — pixel-matched to
// PrintingPrivate PMMediaQuality-view-478x30 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string selectedTray: ""

    signal trayClicked()

    onDkChanged: chevCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 13
        y: 7.5
        text: "Feed From"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 408.5
        y: 3
        width: 57.5
        height: 24
        radius: 6
        color: popMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d4d4d4")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 9
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedTray
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chevCanvas
            x: parent.width - 20
            y: 5
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#dedede" : "#222222"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 5.2)
                ctx.lineTo(6, 2.2)
                ctx.lineTo(9, 5.2)
                ctx.moveTo(3, 8.8)
                ctx.lineTo(6, 11.8)
                ctx.lineTo(9, 8.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: root.trayClicked()
        }
    }
}
