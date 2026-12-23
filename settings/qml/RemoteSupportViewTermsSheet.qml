import QtQuick
import Ambrosia 1.0

// Remote Support screen-view consent sheet matched to macOS 27.3
// SSInvitationAgent.app/AppleSupportTerms.nib (468x236).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string heading: "Ambrosia Support is requesting permission to view your computer screen."
    property string bodyText: "This session may be recorded for quality and service purposes. If there is anything you don’t want visible on your screen, remove it before your session begins. Click Agree to accept the terms."

    signal declined()
    signal agreed()

    implicitWidth: 468
    implicitHeight: 236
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

    // Original Ambrosia 64x64 white-squircle blue support shield emblem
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

            // Original blue shield + cross support icon
            ctx.fillStyle = "#007aff"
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
        width: 356
        text: root.matchNib
            ? "Apple Support is requesting permission to view your computer screen."
            : root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryInk
        wrapMode: Text.WordWrap
    }

    Text {
        x: 92
        y: 60
        width: 344
        text: root.matchNib
            ? "This session will be recorded for quality and service purposes and may be held for up to two years on our systems in a manner that could be associated with you. If there is anything you don’t want Apple to see on your screen, remove it from the view before your session begins. Click Agree to accept the terms provided <<HYPERLINK>>."
            : root.bodyText
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.primaryInk
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 306.5
        y: 192
        width: 69.5
        height: 24
        radius: 6
        color: decMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Decline"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: decMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.declined()
        }
    }

    Rectangle {
        x: 388
        y: 192
        width: 60
        height: 24
        radius: 6
        color: agrMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Agree"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: agrMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.agreed()
        }
    }
}
