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
    readonly property color titleColor: dark ? "#fafafa" : "#060606"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color fillColor: "#aaaaaa"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#434141" : "#dbdbdb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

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
            if (!ctx) return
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
