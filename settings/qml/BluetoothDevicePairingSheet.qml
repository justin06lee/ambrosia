// macOS 26 Bluetooth Device Pairing selector sheet (IOBluetoothUI).
// Pixel-matched against macOS 26 DevicePairingSelector-win-525x282 (525×282 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 525
    implicitHeight: 282
    width: implicitWidth
    height: implicitHeight

    property bool canPair: false

    signal doneRequested()
    signal pairRequested()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color disabledBtnFill: dark ? "#262626" : "#ececec"
    readonly property color disabledTextColor: dark ? "#5c5c5c" : "#afafaf"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Vector Bluetooth squircle icon (x:26 y:21 w:52 h:52)
    Canvas {
        id: btIcon
        x: 26
        y: 21
        width: 52
        height: 52
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var r = 12, w = width, h = height
            var grad = ctx.createLinearGradient(0, 0, 0, h)
            grad.addColorStop(0.00, "#0cb2fa")
            grad.addColorStop(0.25, "#0aa6fa")
            grad.addColorStop(0.50, "#0694fc")
            grad.addColorStop(0.75, "#0483fc")
            grad.addColorStop(1.00, "#0275fc")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(r, 0)
            ctx.lineTo(w - r, 0)
            ctx.arcTo(w, 0, w, r, r)
            ctx.lineTo(w, h - r)
            ctx.arcTo(w, h, w - r, h, r)
            ctx.lineTo(r, h)
            ctx.arcTo(0, h, 0, h - r, r)
            ctx.lineTo(0, r)
            ctx.arcTo(0, 0, r, 0, r)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 3.1
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(17.5, 17.5)
            ctx.lineTo(34.0, 34.0)
            ctx.lineTo(26.0, 42.0)
            ctx.lineTo(26.0, 10.0)
            ctx.lineTo(34.0, 18.0)
            ctx.lineTo(17.5, 34.5)
            ctx.stroke()
        }
    }

    Text {
        x: 94
        y: 16
        text: "Pair with a Bluetooth Device"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Text {
        x: 94
        y: 39
        width: 420
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: "Select a Bluetooth device from the list of devices. If your device is not found\nmake sure it is \"discoverable\""
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    Text {
        x: 20
        y: 98
        text: "Bluetooth Devices"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Done button (x:349 y:239 w:72 h:24)
    Rectangle {
        x: 349
        y: 239
        width: 72
        height: 24
        radius: 6
        color: doneArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Done"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: doneArea
            anchors.fill: parent
            onClicked: root.doneRequested()
        }
    }

    // Pair button (x:433 y:239 w:72 h:24, disabled by default)
    Rectangle {
        x: 433
        y: 239
        width: 72
        height: 24
        radius: 6
        color: root.canPair ? (pairArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill) : root.disabledBtnFill

        Text {
            anchors.centerIn: parent
            text: "Pair"
            color: root.canPair ? root.textColor : root.disabledTextColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: pairArea
            anchors.fill: parent
            enabled: root.canPair
            onClicked: root.pairRequested()
        }
    }
}
