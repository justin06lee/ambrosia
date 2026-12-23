import QtQuick
import Ambrosia

// macOS 27.3 ACDEClient.framework ACDVerifyCodeViewController.nib (600x190):
// Verification code entry sheet with code slot container, error line, Send New Code, Go Back, and Continue.
Item {
    id: root
    implicitWidth: 600
    implicitHeight: 190

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: "Enter verification code"
    property string errorText: matchNib ? "This Apple ID has been disabled for security reasons." : ""

    signal sendNewCodeClicked()
    signal goBackClicked()
    signal continueClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color errColor: "#f65310"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia sky-blue folder + shortcut badge emblem (64x64 at x=20, y=22).
    Canvas {
        x: 20
        y: 22
        width: 64
        height: 64
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()

            ctx.fillStyle = "#48b6ee"
            ctx.beginPath()
            ctx.roundedRect(3, 8, 22, 12, 3, 3)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(3, 12, 58, 42, 4.5, 4.5)
            ctx.fill()

            var grad = ctx.createLinearGradient(0, 17, 0, 55)
            grad.addColorStop(0.0, "#66cdfc")
            grad.addColorStop(1.0, "#47baf3")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.roundedRect(3, 17, 58, 37, 4.5, 4.5)
            ctx.fill()

            ctx.fillStyle = "rgba(0,0,0,0.18)"
            ctx.beginPath()
            ctx.roundedRect(4, 53.5, 56, 1.5, 1, 1)
            ctx.fill()

            ctx.beginPath()
            ctx.arc(10, 52, 8.5, 0, Math.PI * 2)
            ctx.fillStyle = isDark ? "#e6e6e6" : "#ffffff"
            ctx.fill()
            ctx.lineWidth = 0.8
            ctx.strokeStyle = isDark ? "rgba(0,0,0,0.4)" : "rgba(0,0,0,0.22)"
            ctx.stroke()

            ctx.fillStyle = "#1a1a1a"
            ctx.beginPath()
            ctx.moveTo(6.8, 56.2)
            ctx.quadraticCurveTo(6.8, 50.8, 10.6, 50.4)
            ctx.lineTo(10.6, 48.2)
            ctx.lineTo(14.5, 51.3)
            ctx.lineTo(10.6, 54.4)
            ctx.lineTo(10.6, 52.3)
            ctx.quadraticCurveTo(8.2, 52.5, 7.6, 56.2)
            ctx.closePath()
            ctx.fill()

            ctx.restore()
        }
    }

    Text {
        x: 100
        y: 20
        width: 480
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    // Verification code slot container (x=100, y=56, w=400, h=48)
    Item {
        id: codeSlot
        x: 100
        y: 56
        width: 400
        height: 48
    }

    Text {
        visible: root.errorText.length > 0
        x: 100
        y: 112
        width: 480
        text: root.errorText
        color: root.errColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        elide: Text.ElideRight
    }

    // Send New Code button
    Rectangle {
        x: 100
        y: 146
        width: 121.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Send New Code"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.sendNewCodeClicked()
        }
    }

    // Go Back button
    Rectangle {
        x: 414.5
        y: 146
        width: 75
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Go Back"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.goBackClicked()
        }
    }

    // Continue button
    Rectangle {
        x: 501.5
        y: 146
        width: 78.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Continue"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.continueClicked()
        }
    }
}
