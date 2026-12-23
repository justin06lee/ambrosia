// AutomatorWaitActionSheet.qml — macOS 27.3 Automator Wait for User Action floating instruction panel
// Nib: Wait for User Action.action/floatingPanel.nib (389x111)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 389
    implicitHeight: 111
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string instructions: "This is where the instructions go. Tell the user to do something and then click the \u201cContinue\u201d button."

    signal continueClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    // Original Ambrosia friendly silver/cyan automation-bot 48x48 emblem
    Canvas {
        id: botEmblem
        x: 18; y: 16; width: 48; height: 48
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            // Soft drop shadow
            ctx.fillStyle = root.dark ? "rgba(0,0,0,0.38)" : "rgba(0,0,0,0.16)"
            ctx.beginPath()
            ctx.ellipse(11, 41, 26, 5)
            ctx.fill()

            // Metallic torso
            var bodyGrad = ctx.createLinearGradient(14, 22, 34, 42)
            bodyGrad.addColorStop(0.0, "#eef1f5")
            bodyGrad.addColorStop(0.5, "#cfd5de")
            bodyGrad.addColorStop(1.0, "#8f98a6")
            ctx.fillStyle = bodyGrad
            ctx.beginPath()
            ctx.roundedRect(15, 22, 18, 17, 7, 7)
            ctx.fill()

            // Feet
            ctx.fillStyle = "#9aa3b0"
            ctx.beginPath()
            ctx.roundedRect(16, 37, 6.5, 6, 3, 3)
            ctx.roundedRect(25.5, 37, 6.5, 6, 3, 3)
            ctx.fill()

            // Spherical silver head
            var headGrad = ctx.createLinearGradient(12, 4, 36, 24)
            headGrad.addColorStop(0.0, "#ffffff")
            headGrad.addColorStop(0.55, "#d8dee7")
            headGrad.addColorStop(1.0, "#97a1b0")
            ctx.fillStyle = headGrad
            ctx.beginPath()
            ctx.roundedRect(12, 5, 24, 17, 8.5, 8.5)
            ctx.fill()

            // Glowing cyan visor
            var visorGrad = ctx.createLinearGradient(17, 10, 31, 17)
            visorGrad.addColorStop(0.0, "#38c6ff")
            visorGrad.addColorStop(1.0, "#0b74e5")
            ctx.fillStyle = visorGrad
            ctx.beginPath()
            ctx.roundedRect(17, 10, 14, 6.5, 3.2, 3.2)
            ctx.fill()

            // Visor specular highlight
            ctx.fillStyle = "rgba(255,255,255,0.65)"
            ctx.beginPath()
            ctx.roundedRect(19, 11.2, 10, 1.8, 0.9, 0.9)
            ctx.fill()

            // Steel baton held diagonally
            ctx.save()
            ctx.translate(24, 30)
            ctx.rotate(-0.65)
            var barGrad = ctx.createLinearGradient(-15, -3, 15, 3)
            barGrad.addColorStop(0.0, "#5e6674")
            barGrad.addColorStop(0.5, "#bfc7d4")
            barGrad.addColorStop(1.0, "#4f5663")
            ctx.fillStyle = barGrad
            ctx.beginPath()
            ctx.roundedRect(-15, -2.5, 30, 5, 2, 2)
            ctx.fill()
            ctx.restore()
        }
        Connections {
            target: root
            function onDarkChanged() { botEmblem.requestPaint() }
        }
    }

    Text {
        x: 81; y: 16; width: 290
        text: root.instructions
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    Rectangle {
        x: 309; y: 82; width: 70; height: 20; radius: 5.5
        color: contMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.controlTextColor
        }
        MouseArea {
            id: contMa
            anchors.fill: parent
            onClicked: root.continueClicked()
        }
    }
}
