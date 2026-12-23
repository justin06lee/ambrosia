// WebHttpAuthSheet.qml — macOS 27.3 WebKit HTTP Authentication login dialog
// Nib: WebKitLegacy.framework/WebAuthenticationPanel.nib (424x254)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 424
    implicitHeight: 254
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string serverHost: "www.server.com"
    property string realmText: matchNib ? "<-- do not localize; will contain realm name -->" : "Protected Area"
    property string userName: ""
    property string passwordText: ""
    property bool rememberKeychain: false

    signal cancelled()
    signal loginRequested(string user, string pass, bool remember)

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
    readonly property color chkMark: dark ? "#e7e7e7" : "#2c2c2c"

    color: bgColor

    component FieldFrame: Canvas {
        id: ff
        width: 232; height: 24
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldFill
            ctx.strokeStyle = root.fieldBorder
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, 231.0, 23.0, 6.0, 6.0)
            ctx.fill()
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { ff.requestPaint() }
        }
    }

    Text {
        x: 101; y: 20; width: 306
        text: "To view this page, you must log in to this area on " + root.serverHost + ":"
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        color: root.labelColor
    }

    Text {
        x: 113; y: 62; width: 282
        text: root.realmText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }

    Text {
        x: 101; y: 87; width: 306
        text: "Your password will be sent unencrypted."
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
    }

    Text {
        x: 101; y: 118; width: 68
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    FieldFrame {
        x: 173; y: 114
        TextInput {
            x: 6; y: 4; width: 220; height: 16
            text: root.userName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
            onTextChanged: root.userName = text
        }
    }

    Text {
        x: 101; y: 148; width: 68
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }
    FieldFrame {
        x: 173; y: 144
        TextInput {
            x: 6; y: 4; width: 220; height: 16
            text: root.passwordText
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
            clip: true
            onTextChanged: root.passwordText = text
        }
    }

    Item {
        x: 102; y: 179; width: 280; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.rememberKeychain ? root.chkOnFill : root.chkOffFill
            Canvas {
                anchors.fill: parent
                visible: root.rememberKeychain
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
                    function onDarkChanged() { parent.requestPaint() }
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
            onClicked: root.rememberKeychain = !root.rememberKeychain
        }
    }

    Rectangle {
        x: 242; y: 214; width: 84; height: 24; radius: 6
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
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 326; y: 214; width: 84; height: 24; radius: 6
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
            onClicked: root.loginRequested(root.userName, root.passwordText, root.rememberKeychain)
        }
    }
}
