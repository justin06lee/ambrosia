import QtQuick
import Ambrosia 1.0

// macOS 27.3 Setup Assistant.app BetaEnrollmentWindow.nib (558x115)
// Software Update beta program re-enrollment confirmation sheet.
Item {
    id: root
    implicitWidth: 558
    implicitHeight: 115
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string titleText: "<Title>"
    property string descriptionText: "<Description>"
    property string noText: "<No>"
    property string yesText: "<Yes>"

    signal declined()
    signal accepted()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color buttonFill: dark ? "#353333" : "#ebebeb"
    readonly property color buttonPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color buttonText: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 60x60 software update arrows + gear icon
    Canvas {
        x: 20
        y: 20
        width: 60
        height: 60
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.antialiasing = true

            var cx = 30, cy = 30
            // Outer circular update arrows
            ctx.strokeStyle = "#164e8c"
            ctx.lineWidth = 4.2
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.arc(cx, cy, 22, -Math.PI * 0.72, -Math.PI * 0.04)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(cx, cy, 22, Math.PI * 0.28, Math.PI * 0.96)
            ctx.stroke()

            // Arrowheads
            ctx.fillStyle = "#164e8c"
            ctx.beginPath()
            ctx.moveTo(52, 34)
            ctx.lineTo(45, 25)
            ctx.lineTo(58, 25)
            ctx.closePath()
            ctx.fill()
            ctx.beginPath()
            ctx.moveTo(8, 26)
            ctx.lineTo(15, 35)
            ctx.lineTo(2, 35)
            ctx.closePath()
            ctx.fill()

            // Inner bright blue gear
            ctx.strokeStyle = "#0a84ff"
            ctx.lineWidth = 3.0
            ctx.beginPath()
            ctx.arc(cx, cy, 8.5, 0, Math.PI * 2)
            ctx.stroke()
            for (var i = 0; i < 12; i++) {
                var a = i * Math.PI / 6
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 9.5, cy + Math.sin(a) * 9.5)
                ctx.lineTo(cx + Math.cos(a) * 12.8, cy + Math.sin(a) * 12.8)
                ctx.stroke()
            }
            ctx.fillStyle = "#0a84ff"
            ctx.beginPath()
            ctx.arc(cx, cy, 2.8, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    Text {
        x: 86
        y: 20
        width: 454
        height: 19
        text: root.titleText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 15
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 86
        y: 47
        width: 454
        height: 16
        text: root.descriptionText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 403.5
        y: 71
        width: 60.5
        height: 24
        radius: 6
        color: noMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.noText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: noMa
            anchors.fill: parent
            onClicked: root.declined()
        }
    }

    Rectangle {
        x: 476
        y: 71
        width: 62
        height: 24
        radius: 6
        color: yesMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.yesText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: yesMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
