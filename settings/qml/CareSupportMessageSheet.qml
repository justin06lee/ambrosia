import QtQuick
import Ambrosia 1.0

// Care Support message alert sheet matched to macOS 27.3
// SSInvitationAgent.app/AppleCareMessage.nib (389x140).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string heading: "Ambrosia Care sent the following message:"
    property string messageText: ""

    signal acknowledged()

    implicitWidth: 389
    implicitHeight: 140
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ebebeb" : "#212121"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 64x64 white-squircle crimson care-shield emblem
    Canvas {
        x: 20
        y: 20
        width: 64
        height: 64
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)

            var r = 14
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.moveTo(r, 0)
            ctx.lineTo(64 - r, 0)
            ctx.quadraticCurveTo(64, 0, 64, r)
            ctx.lineTo(64, 64 - r)
            ctx.quadraticCurveTo(64, 64, 64 - r, 64)
            ctx.lineTo(r, 64)
            ctx.quadraticCurveTo(0, 64, 0, 64 - r)
            ctx.lineTo(0, r)
            ctx.quadraticCurveTo(0, 0, r, 0)
            ctx.closePath()
            ctx.fill()

            ctx.fillStyle = "#c8102e"
            ctx.beginPath()
            ctx.moveTo(32, 12)
            ctx.lineTo(48, 18)
            ctx.lineTo(48, 33)
            ctx.quadraticCurveTo(48, 46, 32, 53)
            ctx.quadraticCurveTo(16, 46, 16, 33)
            ctx.lineTo(16, 18)
            ctx.closePath()
            ctx.fill()

            ctx.fillStyle = "#ffffff"
            ctx.fillRect(29, 22, 6, 18)
            ctx.fillRect(23, 28, 18, 6)
        }
    }

    Text {
        x: 92
        y: 20
        width: 280
        height: 16
        text: root.matchNib ? "AppleCare sent the following message:" : root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 92
        y: 44
        width: 280
        height: 36
        text: root.matchNib ? "DO NOT TRANSLATE" : root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 299
        y: 96
        width: 70
        height: 24
        radius: 6
        color: okMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.acknowledged()
        }
    }
}
