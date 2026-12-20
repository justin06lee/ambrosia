import QtQuick
import Ambrosia

// macOS 27.3 Bluetooth File Exchange — Gathering transfer information pane (OBEXAgent/ObjectPushHandler.nib, 388×114)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property string statusText: qsTr("Gathering transfer information...")
    property real progress: 0.0

    implicitWidth: 388
    implicitHeight: 114
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#242222" : "#ffffff"

    onDkChanged: progressTrackCanvas.requestPaint()
    onProgressChanged: progressTrackCanvas.requestPaint()

    Text {
        x: 0
        y: 10.5
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.statusText
        color: root.dk ? "#e5e5e5" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    // Pill progress bar (18, 39, 352×8, r=4)
    Canvas {
        id: progressTrackCanvas
        x: 18
        y: 39
        width: 352
        height: 8
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var dk = root.dk
            // Track fill
            ctx.fillStyle = dk ? "#3b3a3a" : "#f3f3f3"
            ctx.beginPath()
            ctx.roundedRect(0.25, 0.25, width - 0.5, height - 0.5, 3.75, 3.75)
            ctx.fill()
            // 0.5pt outer hairline
            ctx.strokeStyle = dk ? "#454444" : "#e5e5e5"
            ctx.lineWidth = 0.5
            ctx.stroke()

            // Leading indicator pill (4pt wide at progress=0, scales with progress)
            var clamped = Math.max(0, Math.min(1, root.progress))
            var fillW = clamped > 0 ? Math.max(8, clamped * width) : 4
            ctx.fillStyle = clamped > 0 ? (dk ? "#0d7eff" : "#0078fb") : "#a9a9a9"
            ctx.beginPath()
            ctx.roundedRect(0, 0, fillW, height, fillW < height ? fillW / 2 : 4, 4)
            ctx.fill()
        }
    }
}
