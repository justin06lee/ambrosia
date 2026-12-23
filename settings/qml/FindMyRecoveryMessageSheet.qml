import QtQuick
import Ambrosia

// macOS 27.3 FindMyMacMessenger.app RecoveryMessage.nib (470x139):
// Lost device recovery message alert with green radar emblem, message text view, and OK button.
Item {
    id: root
    implicitWidth: 470
    implicitHeight: 139

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: "Important message"
    property string messageBody: ""

    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 64x64 emerald-green locator radar emblem (x=27, y=14)
    Canvas {
        x: 27
        y: 14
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

            var cx = 32, cy = 32
            // Outer silver bezel disc
            ctx.beginPath()
            ctx.arc(cx, cy, 29.0, 0, Math.PI * 2)
            ctx.fillStyle = "#d9d9d9"
            ctx.fill()

            // Outer emerald radar disc
            ctx.beginPath()
            ctx.arc(cx, cy, 26.5, 0, Math.PI * 2)
            ctx.fillStyle = "#31c759"
            ctx.fill()

            // Inner lighter radar ring
            ctx.beginPath()
            ctx.arc(cx, cy, 17.5, 0, Math.PI * 2)
            ctx.fillStyle = "#48d66b"
            ctx.fill()

            // Upper blue directional radar cone
            ctx.save()
            ctx.beginPath()
            ctx.arc(cx, cy, 26.5, 0, Math.PI * 2)
            ctx.clip()
            var beam = ctx.createLinearGradient(cx, cy - 26, cx, cy)
            beam.addColorStop(0.0, "rgba(0,122,255,0.65)")
            beam.addColorStop(1.0, "rgba(0,122,255,0.95)")
            ctx.beginPath()
            ctx.moveTo(cx, cy)
            ctx.arc(cx, cy, 27, -Math.PI * 0.68, -Math.PI * 0.32)
            ctx.closePath()
            ctx.fillStyle = beam
            ctx.fill()
            ctx.restore()

            // Center beacon pin (white ring + blue core)
            ctx.beginPath()
            ctx.arc(cx, cy, 7.6, 0, Math.PI * 2)
            ctx.fillStyle = "#ffffff"
            ctx.fill()
            ctx.beginPath()
            ctx.arc(cx, cy, 5.2, 0, Math.PI * 2)
            ctx.fillStyle = "#007aff"
            ctx.fill()

            ctx.restore()
        }
    }

    Text {
        x: 107
        y: 14
        width: 344
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    Text {
        visible: root.messageBody.length > 0
        x: 104
        y: 39
        width: 346
        height: 39
        clip: true
        text: root.messageBody
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    // OK button (x=372, y=96, w=78, h=24)
    Rectangle {
        x: 372
        y: 96
        width: 78
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
