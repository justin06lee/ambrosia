import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string passwordText: ""
    property string verifyText: ""

    implicitWidth: 454
    implicitHeight: 206
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    // Original Ambrosia metallic brass padlock vector emblem (72x72 at x=20, y=20)
    Canvas {
        x: 20; y: 20; width: 72; height: 72
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)

            // Brushed steel shackle
            ctx.save()
            var shGrad = ctx.createLinearGradient(18, 4, 54, 34)
            shGrad.addColorStop(0.0, "#eef1f5")
            shGrad.addColorStop(0.5, "#c5cbd4")
            shGrad.addColorStop(1.0, "#8f96a1")
            ctx.strokeStyle = shGrad
            ctx.lineWidth = 7.2
            ctx.lineCap = "butt"
            ctx.beginPath()
            ctx.moveTo(18.5, 34)
            ctx.lineTo(18.5, 22)
            ctx.arc(36, 22, 17.5, Math.PI, 0, false)
            ctx.lineTo(53.5, 34)
            ctx.stroke()

            // Inner shackle highlight
            ctx.strokeStyle = "rgba(255,255,255,0.55)"
            ctx.lineWidth = 1.6
            ctx.beginPath()
            ctx.arc(36, 22, 18.8, Math.PI * 1.12, Math.PI * 1.88, false)
            ctx.stroke()
            ctx.restore()

            // Gold/brass lock body (6-arg roundedRect)
            ctx.save()
            var bodyGrad = ctx.createLinearGradient(10, 32, 62, 32)
            bodyGrad.addColorStop(0.0, "#d88d1d")
            bodyGrad.addColorStop(0.18, "#f7c252")
            bodyGrad.addColorStop(0.5, "#f2b844")
            bodyGrad.addColorStop(0.82, "#f0b13b")
            bodyGrad.addColorStop(1.0, "#c87a14")
            ctx.fillStyle = bodyGrad
            ctx.beginPath()
            ctx.roundedRect(10.5, 31.5, 51, 36.5, 3.5, 3.5)
            ctx.fill()

            // Subtle horizontal milled brass grooves
            ctx.strokeStyle = "rgba(180,105,12,0.22)"
            ctx.lineWidth = 0.8
            for (var gy = 36; gy < 66; gy += 3) {
                ctx.beginPath()
                ctx.moveTo(11.5, gy)
                ctx.lineTo(60.5, gy)
                ctx.stroke()
            }

            // Top bevel sheen
            ctx.fillStyle = "rgba(255,244,210,0.65)"
            ctx.fillRect(11.5, 31.8, 49, 1.4)

            // Crisp border
            ctx.strokeStyle = "rgba(148,84,10,0.55)"
            ctx.lineWidth = 0.9
            ctx.beginPath()
            ctx.roundedRect(10.5, 31.5, 51, 36.5, 3.5, 3.5)
            ctx.stroke()
            ctx.restore()
        }
    }

    Text {
        x: 100; y: 20; width: 328
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        text: "Enter a password to encrypt the PDF file(s). Passwords are not stored securely. If you forget this password, you will not be able to open the file(s) or recover the password."
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Text {
        x: 98; y: 108; width: 64; height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Password:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 169; y: 103; width: 266; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 8; y: 5; width: 250; height: 16
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passwordText
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
            onTextEdited: root.passwordText = text
        }
    }

    Text {
        x: 98; y: 142; width: 64; height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Verify:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 169; y: 137; width: 266; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 8; y: 5; width: 250; height: 16
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.verifyText
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
            onTextEdited: root.verifyText = text
        }
    }
}
