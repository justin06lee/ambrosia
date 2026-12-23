import QtQuick
import Ambrosia

// Setup Assistant iCloud local machine password verification pane (macOS 27.3 iCDPLocalSecretView, 736x486).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string machineName: "This Workstation"
    property string promptText: "Enter your password for this Mac to continue setting up iCloud."
    property string password: ""

    implicitWidth: 736
    implicitHeight: 486
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color placeholderInk: root.dark ? "#8b8b8b" : "#9e9e9e"
    readonly property color fieldBg: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia brushed-aluminum workstation emblem (x=320, y=33, w=96, h=96)
    Canvas {
        x: 320
        y: 33
        width: 96
        height: 96
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var topG = ctx.createLinearGradient(0, 28, 0, 44)
            topG.addColorStop(0.0, "#eef0f2")
            topG.addColorStop(1.0, "#c8ccd0")
            ctx.fillStyle = topG
            ctx.beginPath()
            ctx.moveTo(20, 28)
            ctx.lineTo(76, 28)
            ctx.quadraticCurveTo(84, 28, 86, 39)
            ctx.lineTo(10, 39)
            ctx.quadraticCurveTo(12, 28, 20, 28)
            ctx.closePath()
            ctx.fill()

            var bodyG = ctx.createLinearGradient(10, 0, 86, 0)
            bodyG.addColorStop(0.0, "#b8bcc0")
            bodyG.addColorStop(0.22, "#e8ebee")
            bodyG.addColorStop(0.5, "#d6dade")
            bodyG.addColorStop(0.78, "#eceff2")
            bodyG.addColorStop(1.0, "#aeb2b6")
            ctx.fillStyle = bodyG
            ctx.beginPath()
            ctx.roundedRect(10, 38, 76, 32, 6, 6)
            ctx.fill()

            ctx.fillStyle = "#5a5d60"
            ctx.beginPath()
            ctx.roundedRect(16, 69, 64, 3, 1.5, 1.5)
            ctx.fill()

            ctx.fillStyle = "#2b2c2e"
            ctx.beginPath(); ctx.roundedRect(24, 52, 2.5, 7, 1.2, 1.2); ctx.fill()
            ctx.beginPath(); ctx.roundedRect(33, 52, 2.5, 7, 1.2, 1.2); ctx.fill()
            ctx.fillStyle = "#ffffff"
            ctx.beginPath(); ctx.arc(62, 56, 1.1, 0, Math.PI * 2); ctx.fill()
            ctx.fillStyle = "#222325"
            ctx.beginPath(); ctx.arc(71, 56, 2.0, 0, Math.PI * 2); ctx.fill()
        }
    }

    Text {
        x: 312
        y: 137
        width: 112
        height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Johnny\u2019s MacPro" : root.machineName
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Text {
        x: 153
        y: 188
        width: 390
        height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.promptText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Password field with outer-1pt AppKit rim (x=-1, y=220, w=252, h=26)
    Item {
        anchors.fill: parent
        clip: true

        Canvas {
            x: -1
            y: 220
            width: 252
            height: 26
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.beginPath()
                ctx.roundedRect(0.5, 0.5, width - 1.0, height - 1.0, 6.5, 6.5)
                ctx.fillStyle = root.fieldBg
                ctx.fill()
                ctx.strokeStyle = root.fieldRim
                ctx.lineWidth = 1.0
                ctx.stroke()
            }

            Text {
                x: 7
                anchors.verticalCenter: parent.verticalCenter
                visible: root.password.length === 0
                text: "password"
                color: root.placeholderInk
                font.family: Theme.uiFont
                font.pixelSize: 13
            }

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                text: root.password
                onTextEdited: root.password = text
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                clip: true
            }
        }
    }
}
