import QtQuick
import Ambrosia 1.0

// macOS 27.3 CoreServicesUIAgent.app GatekeeperProgress.nib (400x70)
// Compact progress window shown while verifying an application or archive.
Item {
    id: root
    implicitWidth: 400
    implicitHeight: 70
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string statusText: "Verifying\u2026"
    property real progress: 0.0
    property bool cancellable: true

    signal cancelled()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color barRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color barTrack: dark ? "#353333" : "#f0f0f0"
    readonly property color barFill: "#aaaaaa"
    readonly property color cancelBg: dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color cancelPressed: dark ? "#b5b4b4" : "#666666"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 32x32 folder icon with shortcut badge
    Canvas {
        id: appBadge
        x: 12
        y: 26
        width: 32
        height: 32
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.antialiasing = true

            var backGrad = ctx.createLinearGradient(0, 4, 0, 26)
            backGrad.addColorStop(0, "#4eb4f5")
            backGrad.addColorStop(1, "#359be2")
            ctx.fillStyle = backGrad
            ctx.beginPath()
            ctx.moveTo(3, 6)
            ctx.quadraticCurveTo(3, 4, 5, 4)
            ctx.lineTo(11.5, 4)
            ctx.quadraticCurveTo(13, 4, 14, 5.5)
            ctx.lineTo(15, 6.5)
            ctx.lineTo(27, 6.5)
            ctx.quadraticCurveTo(29, 6.5, 29, 8.5)
            ctx.lineTo(29, 25)
            ctx.quadraticCurveTo(29, 27, 27, 27)
            ctx.lineTo(5, 27)
            ctx.quadraticCurveTo(3, 27, 3, 25)
            ctx.closePath()
            ctx.fill()

            var frontGrad = ctx.createLinearGradient(0, 8.5, 0, 27)
            frontGrad.addColorStop(0, "#6dc8fb")
            frontGrad.addColorStop(1, "#44a8ee")
            ctx.fillStyle = frontGrad
            ctx.beginPath()
            ctx.moveTo(3, 10.5)
            ctx.quadraticCurveTo(3, 8.5, 5, 8.5)
            ctx.lineTo(27, 8.5)
            ctx.quadraticCurveTo(29, 8.5, 29, 10.5)
            ctx.lineTo(29, 25)
            ctx.quadraticCurveTo(29, 27, 27, 27)
            ctx.lineTo(5, 27)
            ctx.quadraticCurveTo(3, 27, 3, 25)
            ctx.closePath()
            ctx.fill()

            ctx.fillStyle = "#e7e7e7"
            ctx.beginPath()
            ctx.arc(6.5, 26.5, 4.3, 0, Math.PI * 2)
            ctx.fill()

            ctx.fillStyle = "#161616"
            ctx.beginPath()
            ctx.moveTo(5.0, 28.2)
            ctx.quadraticCurveTo(5.0, 25.8, 7.0, 25.6)
            ctx.lineTo(7.0, 24.6)
            ctx.lineTo(8.8, 26.1)
            ctx.lineTo(7.0, 27.6)
            ctx.lineTo(7.0, 26.6)
            ctx.quadraticCurveTo(5.8, 26.7, 5.6, 28.2)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 54
        y: 25
        width: 320
        height: 14
        text: root.statusText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    // macOS 27.3 progress bar (56, 42.5, 313x6): nested 0.5pt rim + track + #aaaaaa cap
    Rectangle {
        x: 56
        y: 42.5
        width: 313
        height: 6
        radius: 3
        color: root.barRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 2.5
            color: root.barTrack
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: Math.max(3, parent.width * Math.max(0, Math.min(1, root.progress)))
                height: parent.height
                radius: 2.5
                color: root.barFill
            }
        }
    }

    // Circular stop/cancel button (375, 39, 13x13)
    Rectangle {
        visible: root.cancellable
        x: 375
        y: 39
        width: 13
        height: 13
        radius: 6.5
        color: cancelMa.pressed ? root.cancelPressed : root.cancelBg

        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.windowBg
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(4.2, 4.2)
                ctx.lineTo(8.8, 8.8)
                ctx.moveTo(8.8, 4.2)
                ctx.lineTo(4.2, 8.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint() }
            }
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }
}
