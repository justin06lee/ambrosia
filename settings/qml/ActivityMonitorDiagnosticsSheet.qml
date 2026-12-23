import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Activity Monitor — Running System Diagnostics sheet (ActivityMonitor-win-449x178, 449×178)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string headingText: qsTr("Running System Diagnostics...")
    property string messageText: qsTr("When the diagnostic is complete, a Finder window displays\nthe results.")
    property real progress: 0.0

    signal canceled()

    implicitWidth: 449
    implicitHeight: 178
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#242222" : "#ffffff"

    onDkChanged: diagProgressCanvas.requestPaint()
    onProgressChanged: diagProgressCanvas.requestPaint()

    Text {
        x: 20
        y: 20.5
        text: root.headingText
        color: root.dk ? "#e5e5e5" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 44.5
        width: 409
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        text: root.messageText
        color: root.dk ? "#e5e5e5" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        renderType: Text.QtRendering
    }

    // Pill progress bar (20, 102, 409×8, r=4)
    Canvas {
        id: diagProgressCanvas
        x: 20
        y: 102
        width: 409
        height: 8
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var dk = root.dk
            ctx.fillStyle = dk ? "#353333" : "#f0f0f0"
            ctx.beginPath()
            ctx.roundedRect(0.25, 0.25, width - 0.5, height - 0.5, 3.75, 3.75)
            ctx.fill()
            ctx.strokeStyle = dk ? "#3d3b3b" : "#dfdfdf"
            ctx.lineWidth = 0.5
            ctx.stroke()

            var clamped = Math.max(0, Math.min(1, root.progress))
            var fillW = clamped > 0 ? Math.max(8, clamped * width) : 4
            ctx.fillStyle = clamped > 0 ? (dk ? "#0a84ff" : "#007aff") : "#aaaaaa"
            ctx.beginPath()
            ctx.roundedRect(0, 0, fillW, height, fillW < height ? fillW / 2 : 4, 4)
            ctx.fill()
        }
    }

    // Cancel button (363, 134, 66×24, r=7)
    Rectangle {
        x: 363
        y: 134
        width: 66
        height: 24
        radius: 7
        color: root.dk ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            color: root.dk ? "#e5e5e5" : "#303030"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }
}
