import QtQuick
import Ambrosia

// VoiceOver welcome splash pane (macOS 27.3 VOTraining.bundle Splash, 570x140).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string titleText: "Welcome To VoiceOver"
    property string subtitleText: root.matchNib
                                  ? "Welcome To VoiceOver"
                                  : "Learn to navigate your desktop with VoiceOver."
    property bool dontShowAgain: false

    implicitWidth: 570
    implicitHeight: 140
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fafafa" : "#060606"
    readonly property color ctrlOnBg: root.dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlOffBg: root.dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: root.dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 100x100 Accessibility emblem
    Canvas {
        x: 30
        y: 20
        width: 100
        height: 100
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            var grad = ctx.createLinearGradient(0, 6, 0, 94)
            grad.addColorStop(0.0, "#00b4ff")
            grad.addColorStop(1.0, "#0059ee")

            // Outer blue disc
            ctx.beginPath()
            ctx.arc(50, 50, 44, 0, Math.PI * 2)
            ctx.fillStyle = grad
            ctx.fill()

            // Crisp white inner ring
            ctx.beginPath()
            ctx.arc(50, 50, 38.5, 0, Math.PI * 2)
            ctx.strokeStyle = "#f4f8ff"
            ctx.lineWidth = 4.2
            ctx.stroke()

            // Stylized universal accessibility figure
            ctx.fillStyle = "#ffffff"
            ctx.strokeStyle = "#ffffff"
            ctx.lineCap = "round"
            ctx.lineJoin = "round"

            // Head
            ctx.beginPath()
            ctx.arc(50, 29.5, 5.5, 0, Math.PI * 2)
            ctx.fill()

            // Outstretched arms
            ctx.lineWidth = 4.6
            ctx.beginPath()
            ctx.moveTo(30.5, 39.5)
            ctx.quadraticCurveTo(50, 42.5, 69.5, 39.5)
            ctx.stroke()

            // Torso + legs
            ctx.beginPath()
            ctx.moveTo(50, 40.5)
            ctx.lineTo(50, 56.0)
            ctx.moveTo(50, 55.0)
            ctx.lineTo(41.5, 75.5)
            ctx.moveTo(50, 55.0)
            ctx.lineTo(58.5, 75.5)
            ctx.stroke()
        }
    }

    Text {
        x: 150
        y: 20
        width: 400
        text: root.titleText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 22
        font.weight: Font.Bold
    }

    Text {
        x: 150
        y: 56
        width: 400
        text: root.subtitleText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 18
    }

    // Do not show this message again checkbox
    Item {
        x: 150
        y: 97
        width: 240
        height: 16

        Canvas {
            x: 0
            y: 0
            width: 16
            height: 16
            property bool cChecked: root.dontShowAgain
            property bool cDark: root.dark
            onCCheckedChanged: requestPaint()
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.beginPath()
                ctx.roundedRect(0, 0, 16, 16, 4, 4)
                ctx.fillStyle = cChecked ? root.ctrlOnBg : root.ctrlOffBg
                ctx.fill()
                if (cChecked) {
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.2)
                    ctx.lineTo(6.8, 11.1)
                    ctx.lineTo(11.8, 5.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            text: "Do not show this message again"
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.dontShowAgain = !root.dontShowAgain
        }
    }
}
