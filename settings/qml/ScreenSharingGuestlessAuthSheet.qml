import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate ScreenSharing.framework/SSConnectionAuthenticationGuestlessViewController.nib (411x234).
Item {
    id: root
    implicitWidth: 411
    implicitHeight: 234
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string promptText: "Screen Sharing requires a user name and password to sign in to \u201c%@\u201d."
    property string subtitleText: "Enter the user name and password to continue."
    property string userName: ""
    property string password: ""
    property bool rememberPassword: false
    signal cancelRequested()
    signal signInRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color controlOff: dark ? "#393838" : "#e6e6e6"
    readonly property color controlOn: dark ? "#434141" : "#dbdbdb"

    onDarkChanged: iconCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia sky-blue folder + shortcut emblem (64x64).
    Canvas {
        id: iconCanvas
        x: 20; y: 20; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = "#48b6ef"
            ctx.beginPath()
            ctx.moveTo(6, 13); ctx.quadraticCurveTo(6, 9, 10, 9)
            ctx.lineTo(22, 9); ctx.quadraticCurveTo(25, 9, 27, 12)
            ctx.lineTo(29, 14); ctx.lineTo(56, 14)
            ctx.quadraticCurveTo(60, 14, 60, 18); ctx.lineTo(60, 26); ctx.lineTo(6, 26); ctx.closePath()
            ctx.fill()

            var grad = ctx.createLinearGradient(0, 18, 0, 56)
            grad.addColorStop(0.0, "#74d0fb")
            grad.addColorStop(1.0, "#47b5ee")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.roundedRect(6, 18, 54, 37, 5, 5)
            ctx.fill()

            ctx.fillStyle = "#e8e8e8"
            ctx.beginPath()
            ctx.arc(13, 52, 8.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.fillStyle = "#1d1d1f"
            ctx.beginPath()
            ctx.moveTo(10.5, 55.5)
            ctx.quadraticCurveTo(10.5, 50.5, 14.5, 50.5)
            ctx.lineTo(14.5, 48.2); ctx.lineTo(18.0, 51.4); ctx.lineTo(14.5, 54.4)
            ctx.lineTo(14.5, 52.3)
            ctx.quadraticCurveTo(12.2, 52.3, 12.2, 55.5)
            ctx.closePath(); ctx.fill()
        }
    }

    Text {
        x: 94; y: 20; width: 297; height: 34
        text: root.promptText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
    }

    Text {
        x: 94; y: 60; width: 297; height: 16
        text: root.subtitleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 80.5; y: 96; width: 73.5; height: 16
        text: "User Name:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 161; y: 91; width: 231; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.userName
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            clip: true
            onTextEdited: root.userName = text
        }
    }

    Text {
        x: 80.5; y: 127; width: 73.5; height: 16
        text: "Password:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 161; y: 122; width: 231; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            clip: true
            onTextEdited: root.password = text
        }
    }

    Rectangle {
        x: 162; y: 154; width: 16; height: 16; radius: 4
        color: root.rememberPassword ? root.controlOn : root.controlOff
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.rememberPassword = !root.rememberPassword }
    }
    Text {
        x: 184; y: 154; width: 150; height: 16
        text: "Remember password"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 247.5; y: 189.5; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Cancel"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    Rectangle {
        x: 325.5; y: 189.5; width: 65.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Sign In"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.signInRequested() }
    }
}
