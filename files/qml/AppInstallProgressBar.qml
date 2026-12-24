import QtQuick
import Ambrosia

// App Installer Single-App Progress Row (iOS App Installer.app/SingleAppProgress.nib, 399x44).
// Pixel-matched against macOS 27.3 Golden Gate iOS App Installer.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 399
    implicitHeight: 44
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string statusText: ""
    property string placeholderText: "Installation Progress"
    property real progress: 0.5

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textPlaceholder: dk ? "#d1d1d1" : "#404040"
    readonly property color barRim: dk ? "#3d3b3b" : "#dfdfdf"
    readonly property color barTrack: dk ? "#353333" : "#f0f0f0"
    readonly property color barFill: "#aaaaaa"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 32x32 folder+badge emblem (x=12, y=6)
    Canvas {
        id: appBadge
        x: 12
        y: 6
        width: 32
        height: 32
        property bool dark: root.dk
        onDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()

            var tabGrad = ctx.createLinearGradient(0, 4, 0, 12)
            tabGrad.addColorStop(0, "#63c8fa")
            tabGrad.addColorStop(1, "#3ba7eb")
            ctx.fillStyle = tabGrad
            ctx.beginPath()
            ctx.moveTo(3, 7)
            ctx.quadraticCurveTo(3, 4.5, 5.5, 4.5)
            ctx.lineTo(11, 4.5)
            ctx.quadraticCurveTo(12.5, 4.5, 13.5, 6)
            ctx.lineTo(14.5, 7)
            ctx.lineTo(27, 7)
            ctx.quadraticCurveTo(29.5, 7, 29.5, 9.5)
            ctx.lineTo(29.5, 12)
            ctx.lineTo(3, 12)
            ctx.closePath()
            ctx.fill()

            var bodyGrad = ctx.createLinearGradient(0, 8.5, 0, 28)
            bodyGrad.addColorStop(0, "#6fd2ff")
            bodyGrad.addColorStop(0.5, "#50bdf4")
            bodyGrad.addColorStop(1, "#39a4e6")
            ctx.fillStyle = bodyGrad
            ctx.beginPath()
            ctx.roundedRect(2.5, 8.5, 27, 19, 3, 3)
            ctx.fill()

            // Small circular alias badge
            ctx.fillStyle = "#e6e6e6"
            ctx.beginPath()
            ctx.arc(6.5, 26, 4.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = "#1c1c1c"
            ctx.lineWidth = 1.1
            ctx.beginPath()
            ctx.moveTo(5, 28); ctx.quadraticCurveTo(5, 24.5, 8, 24.5)
            ctx.stroke()
            ctx.restore()
        }
    }

    Text {
        x: 56
        y: 6
        width: 331
        height: 14
        text: root.statusText.length > 0 ? root.statusText : root.placeholderText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        color: root.statusText.length > 0 ? root.textPrimary : root.textPlaceholder
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // 331x6 nested-rim progress bar (x=56, y=25)
    Rectangle {
        x: 56
        y: 25
        width: 331
        height: 6
        radius: 3
        color: root.barRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 2.5
            color: root.barTrack
        }

        Rectangle {
            x: 0
            y: 0
            width: Math.max(6, Math.min(parent.width, parent.width * root.progress))
            height: parent.height
            radius: 3
            color: root.barFill
        }
    }
}
