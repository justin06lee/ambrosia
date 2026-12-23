import QtQuick
import Ambrosia 1.0

// macOS 27.3 BluetoothUIServer.app InsecureDeviceWindowController.nib (515x132)
// Security alert when a Bluetooth device attempts an unencrypted/insecure connection.
Item {
    id: root
    implicitWidth: 515
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string messageText: "<<Do not localize>>%@ is trying to connect using an insecure Bluetooth connection. \\nInsecure Bluetooth accessories can be used to control your computer or gain access to your data.\""
    property string dontAllowText: "Don't Allow"
    property string allowText: "Allow"

    signal denied()
    signal allowed()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color buttonFill: dark ? "#353333" : "#ebebeb"
    readonly property color buttonPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color buttonText: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 64x64 Bluetooth app icon
    Canvas {
        x: 24
        y: 15
        width: 64
        height: 64
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.antialiasing = true

            var x = 6, y = 6, w = 52, h = 52, r = 12.5
            var g = ctx.createLinearGradient(0, y, 0, y + h)
            g.addColorStop(0, "#12a5ff")
            g.addColorStop(1, "#0069ff")
            ctx.fillStyle = g
            ctx.beginPath()
            ctx.moveTo(x + r, y)
            ctx.lineTo(x + w - r, y)
            ctx.quadraticCurveTo(x + w, y, x + w, y + r)
            ctx.lineTo(x + w, y + h - r)
            ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h)
            ctx.lineTo(x + r, y + h)
            ctx.quadraticCurveTo(x, y + h, x, y + h - r)
            ctx.lineTo(x, y + r)
            ctx.quadraticCurveTo(x, y, x + r, y)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 3.1
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(24.5, 24.5)
            ctx.lineTo(40.5, 39.5)
            ctx.lineTo(32.0, 47.5)
            ctx.lineTo(32.0, 16.5)
            ctx.lineTo(40.5, 24.5)
            ctx.lineTo(24.5, 39.5)
            ctx.stroke()
        }
    }

    Text {
        x: 94
        y: 15
        width: 403
        height: 65
        text: root.messageText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }

    Rectangle {
        x: 295
        y: 89
        width: 93
        height: 24
        radius: 6
        color: denyMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.dontAllowText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: denyMa
            anchors.fill: parent
            onClicked: root.denied()
        }
    }

    Rectangle {
        x: 405
        y: 89
        width: 90
        height: 24
        radius: 6
        color: allowMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.allowText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: allowMa
            anchors.fill: parent
            onClicked: root.allowed()
        }
    }
}
