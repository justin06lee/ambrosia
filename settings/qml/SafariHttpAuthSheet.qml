// SafariHttpAuthSheet.qml — macOS 27.3 Safari HTTP Authentication dialog
// Nib: Safari.framework/AuthenticationDialog.nib (416x228)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 416
    implicitHeight: 228
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string serverHost: "www.server.com"
    property bool unencryptedWarning: true
    property string userName: ""
    property string password: ""
    property bool rememberInKeychain: false

    signal cancelClicked()
    signal logInClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color checkTextColor: dark ? "#e3e3e3" : "#343434"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkMark: dark ? "#e3e2e2" : "#212121"

    color: bgColor

    // Original Ambrosia 64x64 blue folder + shortcut emblem
    Canvas {
        id: folderIcon
        x: 20; y: 20; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            ctx.fillStyle = "#48b6f2"
            ctx.beginPath()
            ctx.roundedRect(3, 8, 22, 12, 4, 4)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(3, 12, 58, 42, 6, 6)
            ctx.fill()

            var fg = ctx.createLinearGradient(0, 17, 0, 56)
            fg.addColorStop(0.0, "#6fd0ff")
            fg.addColorStop(1.0, "#43b4f0")
            ctx.fillStyle = fg
            ctx.beginPath()
            ctx.roundedRect(3, 17, 58, 39, 6, 6)
            ctx.fill()

            ctx.fillStyle = "#ececec"
            ctx.strokeStyle = "rgba(0,0,0,0.22)"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.arc(10.5, 53.5, 8.2, 0, Math.PI * 2)
            ctx.fill()
            ctx.stroke()

            ctx.fillStyle = "#1c1c1c"
            ctx.beginPath()
            ctx.moveTo(7.8, 57.5)
            ctx.quadraticCurveTo(7.4, 52.0, 11.4, 51.6)
            ctx.lineTo(11.4, 49.4)
            ctx.lineTo(15.2, 52.4)
            ctx.lineTo(11.4, 55.4)
            ctx.lineTo(11.4, 53.4)
            ctx.quadraticCurveTo(9.4, 53.7, 9.2, 57.5)
            ctx.closePath()
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { folderIcon.requestPaint() }
        }
    }

    Text {
        x: 92; y: 20; width: 304
        wrapMode: Text.WordWrap
        text: "To view this page, you must log in to this area on " + root.serverHost + ":"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Text {
        x: 92; y: 60; width: 304
        visible: root.unencryptedWarning
        text: "Your password will be sent unencrypted."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }

    // Name row
    Text {
        x: 90; y: 86; width: 68
        horizontalAlignment: Text.AlignRight
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    Rectangle {
        x: 165; y: 81; width: 232; height: 26; radius: 7
        color: root.fieldBorder
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.userName
                onTextEdited: root.userName = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelColor
                clip: true
            }
        }
    }

    // Password row
    Text {
        x: 90; y: 120; width: 68
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    Rectangle {
        x: 165; y: 115; width: 232; height: 26; radius: 7
        color: root.fieldBorder
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 6
            color: root.fieldFill
            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                text: root.password
                onTextEdited: root.password = text
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelColor
                clip: true
            }
        }
    }

    // Remember checkbox
    Item {
        x: 92; y: 148; width: 304; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.rememberInKeychain ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: chkMarkCanvas
                anchors.fill: parent
                visible: root.rememberInKeychain
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.chkMark
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { chkMarkCanvas.requestPaint() }
                }
            }
        }
        Text {
            x: 22; y: 0
            text: "Remember this password in my keychain"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkTextColor
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.rememberInKeychain = !root.rememberInKeychain
        }
    }

    // Buttons
    Rectangle {
        x: 252; y: 184; width: 66; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 330; y: 184; width: 66; height: 24; radius: 6
        color: loginMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Log In"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }
        MouseArea {
            id: loginMa
            anchors.fill: parent
            onClicked: root.logInClicked()
        }
    }
}
