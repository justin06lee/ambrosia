import QtQuick
import Ambrosia 1.0

// macOS 27.3 loginwindow.app LoginKeychainUI.nib (539x212)
// Dialog offering to update the login keychain password or create a new keychain.
Item {
    id: root
    implicitWidth: 539
    implicitHeight: 212
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string titleText: "The system was unable to unlock your login keychain."
    property string bodyText: "If you remember your old password you can update the keychain password. If you do not remember your old password, you can create a new login keychain.\n\nWould you like to update the password or create a new keychain?"
    property string createNewText: "Create New Keychain"
    property string updatePasswordText: "Update Keychain Password"

    signal createNewRequested()
    signal updatePasswordRequested()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color buttonFill: dark ? "#353333" : "#ebebeb"
    readonly property color buttonPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color buttonText: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 128x128 metallic keyring illustration
    Canvas {
        id: keyringArt
        x: 0
        y: 20
        width: 128
        height: 128
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.antialiasing = true

            var ringGrad = ctx.createLinearGradient(42, 4, 88, 52)
            ringGrad.addColorStop(0, "#d4d6d8")
            ringGrad.addColorStop(0.5, "#8f9296")
            ringGrad.addColorStop(1, "#c8cacd")
            ctx.strokeStyle = ringGrad
            ctx.lineWidth = 4.5
            ctx.beginPath()
            ctx.arc(64, 24, 21, 0, Math.PI * 2)
            ctx.stroke()

            ctx.strokeStyle = "rgba(255,255,255,0.45)"
            ctx.lineWidth = 1.2
            ctx.beginPath()
            ctx.arc(64, 24, 22.3, -Math.PI * 0.85, Math.PI * 0.15)
            ctx.stroke()

            function drawKey(angle, tx, ty, bowRx, bowRy, bladeLen, toneA, toneB) {
                ctx.save()
                ctx.translate(tx, ty)
                ctx.rotate(angle)

                var g = ctx.createLinearGradient(-bowRx, 0, bowRx, bladeLen + bowRy)
                g.addColorStop(0, toneA)
                g.addColorStop(0.5, toneB)
                g.addColorStop(1, toneA)

                ctx.fillStyle = g
                ctx.strokeStyle = "rgba(0,0,0,0.28)"
                ctx.lineWidth = 1

                ctx.beginPath()
                ctx.moveTo(-4.5, bowRy - 2)
                ctx.lineTo(-4.5, bowRy + bladeLen)
                ctx.lineTo(-1, bowRy + bladeLen + 4)
                ctx.lineTo(4.5, bowRy + bladeLen - 1)
                ctx.lineTo(4.5, bowRy + bladeLen - 8)
                ctx.lineTo(2.0, bowRy + bladeLen - 11)
                ctx.lineTo(4.5, bowRy + bladeLen - 15)
                ctx.lineTo(1.8, bowRy + bladeLen - 20)
                ctx.lineTo(4.5, bowRy + bladeLen - 25)
                ctx.lineTo(4.5, bowRy - 2)
                ctx.closePath()
                ctx.fill()
                ctx.stroke()

                ctx.beginPath()
                ctx.ellipse(-bowRx, -bowRy, bowRx * 2, bowRy * 2)
                ctx.fill()
                ctx.stroke()

                ctx.fillStyle = root.windowBg
                ctx.beginPath()
                ctx.arc(0, -bowRy + 6.5, 3.2, 0, Math.PI * 2)
                ctx.fill()
                ctx.stroke()

                ctx.restore()
            }

            drawKey(-0.34, 78, 52, 16, 15, 48, "#d0d2d5", "#a4a7ab")
            drawKey(-0.07, 68, 56, 15, 16, 54, "#bfc2c6", "#8c9095")
            drawKey(0.28, 49, 58, 17, 15, 50, "#eceef0", "#c2c5c9")
        }
    }

    Text {
        x: 126
        y: 20
        width: 395
        height: 16
        text: root.titleText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 126
        y: 44
        width: 395
        height: 84
        text: root.bodyText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
    }

    Rectangle {
        x: 166
        y: 168
        width: 153
        height: 24
        radius: 6
        color: createMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.createNewText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: createMa
            anchors.fill: parent
            onClicked: root.createNewRequested()
        }
    }

    Rectangle {
        x: 331
        y: 168
        width: 188
        height: 24
        radius: 6
        color: updateMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.updatePasswordText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: updateMa
            anchors.fill: parent
            onClicked: root.updatePasswordRequested()
        }
    }
}
