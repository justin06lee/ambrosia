// macOS 27.3 Golden Gate Internet Accounts Extension Sign-In pane (InternetAccounts).
// Pixel-matched against macOS 27.3 IAExtensionUI-view-405x266 (405×266 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 405
    implicitHeight: 266
    width: implicitWidth
    height: implicitHeight

    property string loginId: ""
    property string password: ""

    signal cancelled()
    signal signInRequested(string loginId, string password)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderColor: dark ? "#a6a5a5" : "#828282"
    readonly property color legalColor: dark ? "#939393" : "#787878"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 19
        y: 15
        text: "To get started, fill out the following information:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    // Login ID row
    Text {
        x: 20
        y: 52
        width: 87
        horizontalAlignment: Text.AlignRight
        text: "Login ID:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 114
        y: 47
        width: 272
        height: 25
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: root.loginId.length === 0
            text: "Required"
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.loginId
            onTextEdited: root.loginId = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Password row
    Text {
        x: 20
        y: 83
        width: 87
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Rectangle {
        x: 114
        y: 77
        width: 272
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: root.password.length === 0
            text: "Required"
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 13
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
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Legal notice (3 lines)
    Text {
        x: 19
        y: 175
        width: 368
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: "By clicking “Sign In”, you represent that you are legally permitted to\nupload the content and that the content does not violate the\nprovider’s Terms of Use."
        color: root.legalColor
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Cancel button (x:241 y:222 w:66 h:24)
    Rectangle {
        x: 241
        y: 222
        width: 66
        height: 24
        radius: 6
        color: cancelArea.pressed ? (root.dark ? "#444242" : "#dadada") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Sign In button (x:319 y:222 w:66 h:24)
    Rectangle {
        x: 319
        y: 222
        width: 66
        height: 24
        radius: 6
        color: signArea.pressed ? (root.dark ? "#444242" : "#dadada") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Sign In"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: signArea
            anchors.fill: parent
            onClicked: root.signInRequested(root.loginId, root.password)
        }
    }
}
