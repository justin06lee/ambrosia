import QtQuick
import Ambrosia

// Back to My Mac Sign In sheet (AUBTMMUserInfoViewController-view-494x194, 494x199pt).
// Measured against macOS 26 AirPort Utility AUBTMMUserInfoViewController in Dark and Light modes.
Item {
    id: root
    implicitWidth: 494
    implicitHeight: 199
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string appleId: ""
    property string password: ""

    signal cancelled()
    signal signInRequested(string appleId, string password)

    readonly property bool canSignIn: appleId.length > 0 && password.length > 0
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color primaryText: dark ? "#fafafa" : "#060606"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPress: dark ? "#3b3b3b" : "#d6d6d6"
    readonly property color btnText: dark ? "#e8e8e8" : "#1d1d1d"
    readonly property color btnDisabledFill: dark ? "#262626" : "#ececec"
    readonly property color btnDisabledText: dark ? "#5c5c5c" : "#afafaf"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Back to My Mac"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryText
    }

    Rectangle {
        x: 20
        y: 43.5
        width: 454
        height: 1
        color: root.sepColor
    }

    Text {
        x: 18
        y: 57
        width: 160
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Apple ID:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 183
        y: 52
        width: 202
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.appleId
            onTextChanged: root.appleId = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
            clip: true
        }
    }

    Text {
        x: 18
        y: 91
        width: 160
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 183
        y: 86
        width: 202
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.password
            onTextChanged: root.password = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
            clip: true
        }
    }

    Rectangle {
        x: 330
        y: 155
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 408
        y: 155
        width: 66
        height: 24
        radius: 6
        color: !root.canSignIn ? root.btnDisabledFill : (signInMa.pressed ? root.btnPress : root.btnFill)

        Text {
            anchors.centerIn: parent
            text: "Sign In"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.canSignIn ? root.btnText : root.btnDisabledText
        }

        MouseArea {
            id: signInMa
            anchors.fill: parent
            enabled: root.canSignIn
            onClicked: root.signInRequested(root.appleId, root.password)
        }
    }
}
