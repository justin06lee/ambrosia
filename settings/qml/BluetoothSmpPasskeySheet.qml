import QtQuick
import Ambrosia 1.0

// macOS 27.3 BluetoothUIServer.app PasskeyWindowControllerSMP.nib (433x159)
// Bluetooth LE SMP passcode entry sheet.
Item {
    id: root
    implicitWidth: 433
    implicitHeight: 159
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string headerPrefix: "Connection Request from:"
    property string deviceName: "< DO NOT LOC >"
    property string subtitleText: "Please enter a passcode shown on remote Bluetooth device."
    property string passcodeLabel: "Passcode"
    property string passcode: ""
    property bool ignoreDevice: false
    property string ignoreLabel: "Ignore this device"
    property string cancelText: "Cancel"
    property string connectText: "Connect"

    signal cancelled()
    signal connected(string passcode)

    readonly property bool connectEnabled: passcode.length > 0
    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color checkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOn: dark ? "#424141" : "#dbdbdb"
    readonly property color checkText: dark ? "#e3e3e3" : "#343434"
    readonly property color buttonFill: dark ? "#353333" : "#ebebeb"
    readonly property color buttonPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color buttonDisabledFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color buttonText: dark ? "#e5e5e5" : "#2c2c2c"
    readonly property color buttonDisabledText: dark ? "#6d6d6d" : "#c3c3c3"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 64x64 Bluetooth app icon
    Canvas {
        x: 20
        y: 20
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
        x: 90
        y: 20
        width: 173
        height: 16
        text: root.headerPrefix
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 267
        y: 20
        width: 148
        height: 16
        text: root.deviceName
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 90
        y: 44
        width: 325
        height: 14
        text: root.subtitleText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 96
        y: 70
        width: 62.5
        height: 16
        text: root.passcodeLabel
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Secure passcode field (outer border x=163.5..336.5, y=65..91)
    Rectangle {
        x: 163.5
        y: 65
        width: 173
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passcode
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            onTextChanged: root.passcode = text
            onAccepted: if (root.connectEnabled) root.connected(root.passcode)
        }
    }

    Item {
        x: 20
        y: 119
        width: 140
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.ignoreDevice ? root.checkOn : root.checkOff

            Canvas {
                visible: root.ignoreDevice
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.checkText
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 5.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: root.ignoreLabel
            color: root.checkText
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.ignoreDevice = !root.ignoreDevice
        }
    }

    Rectangle {
        x: 253.5
        y: 115
        width: 72
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.cancelText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 337.5
        y: 115
        width: 75.5
        height: 24
        radius: 6
        color: root.connectEnabled ? (connMa.pressed ? root.buttonPressed : root.buttonFill) : root.buttonDisabledFill

        Text {
            anchors.centerIn: parent
            text: root.connectText
            color: root.connectEnabled ? root.buttonText : root.buttonDisabledText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: connMa
            anchors.fill: parent
            enabled: root.connectEnabled
            onClicked: root.connected(root.passcode)
        }
    }
}
