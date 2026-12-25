import QtQuick
import QtQuick.Controls
import Ambrosia 1.0

// macOS 27.3 PDFKit.framework PDFPasswordAlert.nib (260x242)
// Centered password alert sheet for encrypted PDF documents.
Item {
    id: root
    implicitWidth: 260
    implicitHeight: 242
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string messageText: "Message Text"
    property string informativeText: "Informative Text"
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
    readonly property color buttonFill: dark ? "#353333" : "#ebebeb"
    readonly property color buttonPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color buttonText: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 64x64 blue folder icon with shortcut badge
    Canvas {
        id: folderIcon
        x: 98
        y: 20
        width: 64
        height: 64
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.antialiasing = true

            // Back folder tab + body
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

            // Front folder face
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

            // Top specular highlight on front flap
            ctx.strokeStyle = "rgba(255,255,255,0.28)"
            ctx.lineWidth = 1
            ctx.beginPath()
            ctx.moveTo(10, 17.5)
            ctx.lineTo(54, 17.5)
            ctx.stroke()

            // Bottom-left circular shortcut badge
            ctx.fillStyle = "#e7e7e7"
            ctx.beginPath()
            ctx.arc(13, 53, 8.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = "rgba(0,0,0,0.18)"
            ctx.lineWidth = 0.75
            ctx.stroke()

            // Curved arrow inside badge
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
        x: 18
        y: 92
        width: 224
        height: 16
        text: root.messageText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Text {
        x: 18
        y: 116
        width: 224
        height: 14
        text: root.informativeText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // Secure text field (outer border at x=39..221, y=149..175)
    Rectangle {
        x: 39
        y: 149
        width: 182
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: pwdInput
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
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

    // Cancel capsule button (20, 194, 104x28, r=14)
    Rectangle {
        id: cancelBtn
        x: 20
        y: 194
        width: 104
        height: 28
        radius: 14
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

    // Unlock capsule button (136, 194, 104x28, r=14)
    Rectangle {
        id: unlockBtn
        x: 136
        y: 194
        width: 104
        height: 28
        radius: 14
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
