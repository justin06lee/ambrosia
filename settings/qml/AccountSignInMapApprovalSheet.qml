import QtQuick
import Ambrosia

// macOS 27.3 FollowUpUI.app FLUIHelperMapWindow.nib (480x335):
// Two-factor sign-in location map approval sheet with cloud emblem, map slot, Don't Allow, and Allow.
Item {
    id: root
    implicitWidth: 480
    implicitHeight: 335

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib
        ? "Your Apple ID is being used to sign in to a new device."
        : "Your account is being used to sign in on a new device."
    property string detailText: matchNib
        ? "<<do not localize>>"
        : "A device near this location is requesting to sign in."

    signal dontAllowClicked()
    signal allowClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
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
        width: 356
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    Text {
        x: 104
        y: 42
        width: 356
        text: root.detailText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
    }

    // Sign-in location map preview container slot (x=104, y=72, w=356, h=199)
    Item {
        id: mapSlot
        x: 104
        y: 72
        width: 356
        height: 199
    }

    // Don't Allow button (x=258, y=291, w=99, h=24)
    Rectangle {
        x: 258
        y: 291
        width: 99
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Don't Allow"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.dontAllowClicked()
        }
    }

    // Allow button (x=375, y=291, w=85, h=24)
    Rectangle {
        x: 375
        y: 291
        width: 85
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Allow"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.allowClicked()
        }
    }
}
