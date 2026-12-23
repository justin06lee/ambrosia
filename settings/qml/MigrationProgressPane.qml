import QtQuick
import Ambrosia 1.0

// macOS 27.3 Setup Assistant.app MigrationProgressView.nib (744x384)
// Device-to-device migration progress pane with transfer diagram, progress bar, and link status.
Item {
    id: root
    implicitWidth: 744
    implicitHeight: 384
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string sourceName: "<DNL> Source Name"
    property string targetName: "This Mac"
    property string statusText: "<<DNL- Status>>"
    property real progress: 0.0
    property string bytesRemainingText: "<<somesuch bytes remaining...>>"
    property string timeRemainingText: "<<somesuch time remaining...>>"
    property string connectionLabel: "Current connection:"
    property string connectionType: "<<WiFi>>"
    property string networkName: "<<WiFi Network Name>>"
    property string suggestionText: "<<Suggest Not WiFi>>"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color arrowColor: dark ? "#9c9b9b" : "#7f7f7f"
    readonly property color barRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color barTrack: dark ? "#353333" : "#f0f0f0"
    readonly property color barFill: "#aaaaaa"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia brushed-aluminum compact desktop mini icon component
    component MiniDesktopIcon: Canvas {
        width: 96
        height: 96
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.antialiasing = true

            // Top bevel face
            var topG = ctx.createLinearGradient(12, 24, 84, 44)
            topG.addColorStop(0, "#d2d4d8")
            topG.addColorStop(0.5, "#eef0f2")
            topG.addColorStop(1, "#cfd1d5")
            ctx.fillStyle = topG
            ctx.beginPath()
            ctx.moveTo(22, 28)
            ctx.lineTo(74, 28)
            ctx.quadraticCurveTo(84, 28, 86, 40)
            ctx.lineTo(86, 46)
            ctx.lineTo(10, 46)
            ctx.lineTo(10, 40)
            ctx.quadraticCurveTo(12, 28, 22, 28)
            ctx.closePath()
            ctx.fill()

            // Brushed aluminum front chassis
            var frontG = ctx.createLinearGradient(10, 0, 86, 0)
            frontG.addColorStop(0, "#aeb1b6")
            frontG.addColorStop(0.18, "#e6e8eb")
            frontG.addColorStop(0.5, "#d8dade")
            frontG.addColorStop(0.82, "#e8eaed")
            frontG.addColorStop(1, "#9ea1a6")
            ctx.fillStyle = frontG
            ctx.beginPath()
            ctx.moveTo(10, 40)
            ctx.lineTo(86, 40)
            ctx.lineTo(86, 62)
            ctx.quadraticCurveTo(86, 68, 79, 68)
            ctx.lineTo(17, 68)
            ctx.quadraticCurveTo(10, 68, 10, 62)
            ctx.closePath()
            ctx.fill()

            // Subtle front ports + status LED
            ctx.fillStyle = "#2b2d30"
            ctx.fillRect(25, 56, 2.2, 6)
            ctx.fillRect(34, 56, 2.2, 6)
            ctx.beginPath()
            ctx.arc(68, 59, 1.8, 0, Math.PI * 2)
            ctx.fill()
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.arc(62, 59, 1.0, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    MiniDesktopIcon {
        x: 226
        y: 17
    }

    // Transfer arrow (352, 48, 40x32)
    Canvas {
        id: xferArrow
        x: 352
        y: 48
        width: 40
        height: 32
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.arrowColor
            ctx.lineWidth = 2.6
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(5, 16)
            ctx.lineTo(34, 16)
            ctx.moveTo(22, 4)
            ctx.lineTo(34, 16)
            ctx.lineTo(22, 28)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { xferArrow.requestPaint() }
        }
    }

    MiniDesktopIcon {
        x: 422
        y: 17
    }

    Text {
        x: 176
        y: 121
        width: 196
        height: 16
        text: root.sourceName
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 390
        y: 121
        width: 160
        height: 16
        text: root.targetName
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 170
        y: 200
        width: 556
        height: 16
        text: root.statusText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Large macOS 27.3 progress bar (172, 242, 400x8)
    Rectangle {
        x: 172
        y: 242
        width: 400
        height: 8
        radius: 4
        color: root.barRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 3.5
            color: root.barTrack
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: Math.max(4, parent.width * Math.max(0, Math.min(1, root.progress)))
                height: parent.height
                radius: 3.5
                color: root.barFill
            }
        }
    }

    Text {
        x: 170
        y: 276
        width: 556
        height: 16
        text: root.bytesRemainingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 170
        y: 302
        width: 556
        height: 16
        text: root.timeRemainingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 170
        y: 338
        width: 109
        height: 14
        text: root.connectionLabel
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 291
        y: 338
        width: 55
        height: 14
        text: root.connectionType
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 347
        y: 338
        width: 227
        height: 14
        text: root.networkName
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 170
        y: 360
        width: 404
        height: 14
        text: root.suggestionText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
}
