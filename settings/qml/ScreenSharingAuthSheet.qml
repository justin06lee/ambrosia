import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate ScreenSharing.framework/SSConnectionAuthenticationViewController.nib (411x252).
Item {
    id: root
    implicitWidth: 411
    implicitHeight: 252
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string promptText: "Screen Sharing requires a user name and password to sign in to \u201c%@\u201d."
    property int connectMode: 1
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
    readonly property color controlInk: dark ? "#e3e2e2" : "#212121"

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
        x: 92; y: 20; width: 299; height: 34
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
        x: 92; y: 66; width: 57; height: 17
        text: "Connect:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Radio 0: By Requesting Permission
    Rectangle {
        x: 155; y: 66; width: 16; height: 16; radius: 8
        color: root.connectMode === 0 ? root.controlOn : root.controlOff
        Rectangle {
            visible: root.connectMode === 0
            anchors.centerIn: parent; width: 6; height: 6; radius: 3
            color: root.controlInk
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.connectMode = 0 }
    }
    Text {
        x: 177; y: 66; width: 160; height: 16
        text: "By Requesting Permission"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // Radio 1: As Registered User
    Rectangle {
        x: 155; y: 84; width: 16; height: 16; radius: 8
        color: root.connectMode === 1 ? root.controlOn : root.controlOff
        Rectangle {
            visible: root.connectMode === 1
            anchors.centerIn: parent; width: 6; height: 6; radius: 3
            color: root.controlInk
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.connectMode = 1 }
    }
    Text {
        x: 177; y: 84; width: 160; height: 16
        text: "As Registered User"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 74; y: 114; width: 73.5; height: 16
        text: "User Name:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 154.5; y: 109; width: 235.5; height: 26; radius: 7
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
        x: 74; y: 146; width: 73.5; height: 16
        text: "Password:"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    Rectangle {
        x: 154.5; y: 141; width: 235.5; height: 26; radius: 7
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
        x: 155.5; y: 172; width: 16; height: 16; radius: 4
        color: root.rememberPassword ? root.controlOn : root.controlOff
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.rememberPassword = !root.rememberPassword }
    }
    Text {
        x: 177.5; y: 172; width: 160; height: 16
        text: "Remember password"
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 247.5; y: 208; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Cancel"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    Rectangle {
        x: 325.5; y: 208; width: 65.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Sign In"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.signInRequested() }
    }
}
