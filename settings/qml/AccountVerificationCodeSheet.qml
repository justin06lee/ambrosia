import QtQuick
import Ambrosia

// macOS 27.3 FollowUpUI.app FLUIHelperCodeWindow.nib (490x209):
// Two-factor verification code display sheet with white-squircle cloud emblem, 26pt code pill box, and Done.
Item {
    id: root
    implicitWidth: 490
    implicitHeight: 209

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib
        ? "Your Apple ID is being used to sign in to a new device."
        : "Account Verification Code"
    property string introText: matchNib
        ? "<<do not localize>>"
        : "Enter this verification code on your other device to sign in:"
    property string codeText: matchNib ? "<<do not localize>>" : "482 915"
    property string footerText: matchNib
        ? "<<do not localize>>"
        : "Do not share this code with anyone."

    signal doneClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color codeBoxBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 64x64 white-squircle sky-blue cloud emblem (x=20, y=20)
    Canvas {
        x: 20
        y: 20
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

            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.roundedRect(4, 4, 56, 56, 12, 12)
            ctx.fill()
            if (!isDark) {
                ctx.lineWidth = 0.8
                ctx.strokeStyle = "#e0e0e0"
                ctx.stroke()
            }

            var grad = ctx.createLinearGradient(12, 18, 52, 46)
            grad.addColorStop(0.0, "#76d7ff")
            grad.addColorStop(0.55, "#33b1ff")
            grad.addColorStop(1.0, "#248ef8")
            ctx.fillStyle = grad

            ctx.beginPath()
            ctx.arc(22.5, 36.5, 9.5, Math.PI * 0.5, Math.PI * 1.5)
            ctx.arc(34.5, 29.0, 12.0, Math.PI * 1.05, Math.PI * 1.92)
            ctx.arc(43.5, 37.0, 8.8, Math.PI * 1.5, Math.PI * 0.5)
            ctx.closePath()
            ctx.fill()

            ctx.restore()
        }
    }

    Text {
        x: 104
        y: 20
        width: 366
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    Text {
        x: 104
        y: 44
        width: 366
        text: root.introText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
    }

    // Verification code rounded pill box (x=104, y=78, w=366, h=36, r=10)
    Rectangle {
        x: 104
        y: 78
        width: 366
        height: 36
        radius: 10
        color: root.codeBoxBg

        Text {
            anchors.centerIn: parent
            text: root.codeText
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 26
            font.weight: Font.Normal
        }
    }

    Text {
        x: 104
        y: 132
        width: 366
        text: root.footerText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
    }

    // Done button (x=385, y=165, w=85, h=24)
    Rectangle {
        x: 385
        y: 165
        width: 85
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Done"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.doneClicked()
        }
    }
}
