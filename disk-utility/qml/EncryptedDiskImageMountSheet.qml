import QtQuick
import Ambrosia 1.0

// macOS 27.3 Setup Assistant.app AuthenticatedMountWindowView.nib (540x136)
// Encrypted disk image unlock sheet prompting for a mount password.
Item {
    id: root
    implicitWidth: 540
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string promptText: "This disk image is encrypted. Please enter the password to unlock it:"
    property string placeholderText: "password"
    property string password: ""
    onPasswordChanged: if (pwdInput.text !== password) pwdInput.text = password
    property string cancelText: "Cancel"
    property string unlockText: "Unlock"

    signal cancelled()
    signal unlocked(string password)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderColor: dark ? "#9a9999" : "#8a8a8a"
    readonly property color buttonFill: dark ? "#353333" : "#ebebeb"
    readonly property color buttonPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color buttonText: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 64x64 sky-blue folder icon with shortcut badge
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

            var backGrad = ctx.createLinearGradient(0, 8, 0, 52)
            backGrad.addColorStop(0, "#4eb4f5")
            backGrad.addColorStop(1, "#359be2")
            ctx.fillStyle = backGrad
            ctx.beginPath()
            ctx.moveTo(6, 12)
            ctx.quadraticCurveTo(6, 8, 10, 8)
            ctx.lineTo(23, 8)
            ctx.quadraticCurveTo(26, 8, 28, 11)
            ctx.lineTo(30, 13)
            ctx.lineTo(54, 13)
            ctx.quadraticCurveTo(58, 13, 58, 17)
            ctx.lineTo(58, 50)
            ctx.quadraticCurveTo(58, 54, 54, 54)
            ctx.lineTo(10, 54)
            ctx.quadraticCurveTo(6, 54, 6, 50)
            ctx.closePath()
            ctx.fill()

            var frontGrad = ctx.createLinearGradient(0, 17, 0, 54)
            frontGrad.addColorStop(0, "#6dc8fb")
            frontGrad.addColorStop(0.55, "#59bbf7")
            frontGrad.addColorStop(1, "#44a8ee")
            ctx.fillStyle = frontGrad
            ctx.beginPath()
            ctx.moveTo(6, 21)
            ctx.quadraticCurveTo(6, 17, 10, 17)
            ctx.lineTo(54, 17)
            ctx.quadraticCurveTo(58, 17, 58, 21)
            ctx.lineTo(58, 50)
            ctx.quadraticCurveTo(58, 54, 54, 54)
            ctx.lineTo(10, 54)
            ctx.quadraticCurveTo(6, 54, 6, 50)
            ctx.closePath()
            ctx.fill()

            ctx.fillStyle = "#e7e7e7"
            ctx.beginPath()
            ctx.arc(13, 53, 8.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = "rgba(0,0,0,0.18)"
            ctx.lineWidth = 0.75
            ctx.stroke()

            ctx.fillStyle = "#161616"
            ctx.beginPath()
            ctx.moveTo(10.2, 56.5)
            ctx.quadraticCurveTo(10.2, 51.8, 14.0, 51.5)
            ctx.lineTo(14.0, 49.4)
            ctx.lineTo(17.5, 52.3)
            ctx.lineTo(14.0, 55.2)
            ctx.lineTo(14.0, 53.3)
            ctx.quadraticCurveTo(11.8, 53.4, 11.4, 56.5)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 90
        y: 20
        width: 396
        height: 32
        text: root.promptText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Secure password field (outer border x=91..521, y=59..85)
    Rectangle {
        x: 91
        y: 59
        width: 430
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.password.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: root.placeholderText
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        TextInput {
            id: pwdInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            onTextChanged: root.password = text
            onAccepted: root.unlocked(root.password)
            Keys.onEscapePressed: root.cancelled()
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    Rectangle {
        x: 375
        y: 92
        width: 66.5
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.cancelText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 453.5
        y: 92
        width: 66.5
        height: 24
        radius: 6
        color: unlockMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.unlockText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        MouseArea {
            id: unlockMa
            anchors.fill: parent
            onClicked: root.unlocked(root.password)
        }
    }
}
