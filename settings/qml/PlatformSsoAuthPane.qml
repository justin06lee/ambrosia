import QtQuick
import Ambrosia

// Platform SSO username & password authentication prompt (macOS 27.3 POUIAuthenticationViewController, 194x74).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string promptLabel: "Sign In"
    property string username: ""
    property string password: ""

    implicitWidth: 194
    implicitHeight: 74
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

    Text {
        x: 0
        y: 0
        width: 194
        height: 14
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Label" : root.promptLabel
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Username & Password fields (outer 1pt AppKit rim at x=-1, w=196, h=24)
    Item {
        anchors.fill: parent
        clip: true

        Canvas {
            x: -1
            y: 21
            width: 196
            height: 24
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
                visible: root.username.length === 0
                text: "Username"
                color: root.placeholderInk
                font.family: Theme.uiFont
                font.pixelSize: 11
            }

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                text: root.username
                onTextEdited: root.username = text
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                clip: true
            }
        }

        Canvas {
            x: -1
            y: 51
            width: 196
            height: 24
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
                text: "Password"
                color: root.placeholderInk
                font.family: Theme.uiFont
                font.pixelSize: 11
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
                font.pixelSize: 11
                clip: true
            }
        }
    }
}
