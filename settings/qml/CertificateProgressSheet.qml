// macOS 27.3 Freeform/Certificate insert progress sheet — pixel-matched to
// CRLInsertProgressPanel-win-325x128 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 325
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string statusText: ""
    property real progress: 0.0

    signal cancelled()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color titleColor: dark ? "#e5e5e5" : "#262626"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: dark ? "#454444" : "#e5e5e5"
    readonly property color fillColor: "#a9a9a9"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dcdcdc"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 18
        y: 20
        width: 289
        height: 16
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.titleColor
        elide: Text.ElideRight
    }

    // Horizontal progress track (20,50 285x8, r: 4, 0.5pt rim + left indicator capsule)
    Canvas {
        id: crlProgCanvas
        x: 20
        y: 50
        width: 285
        height: 8
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var r = 4
            // Track fill
            ctx.beginPath()
            ctx.roundedRect(0.25, 0.25, width - 0.5, height - 0.5, r, r)
            ctx.fillStyle = root.trackFill
            ctx.fill()
            // 0.5pt outer rim
            ctx.strokeStyle = root.trackBorder
            ctx.lineWidth = 0.5
            ctx.stroke()
            // Progress capsule clipped inside track
            ctx.save()
            ctx.beginPath()
            ctx.roundedRect(0, 0, width, height, r, r)
            ctx.clip()
            var fw = Math.max(4, Math.min(width, root.progress * width))
            ctx.fillStyle = root.fillColor
            ctx.beginPath()
            ctx.roundedRect(0, 0.5, fw, height - 1.0, 2, 3.5)
            ctx.fill()
            ctx.restore()
        }
        Connections {
            target: root
            function onDarkChanged() { crlProgCanvas.requestPaint() }
            function onProgressChanged() { crlProgCanvas.requestPaint() }
        }
    }

    // Cancel push button (239,84 66x24, r: 6)
    Rectangle {
        x: 239
        y: 84
        width: 66
        height: 24
        radius: 6
        color: cancelBtnMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: cancelBtnMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }
}
