import QtQuick
import Ambrosia

// Back to My Mac Sign In sheet (AirPort Utility.app/AUBTMMUserInfoViewController.nib, 494x199pt).
// Measured against macOS 27.3 AirPort Utility AUBTMMUserInfoViewController in Dark and Light modes.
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
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#e5e5e5" : "#262626"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPress: dark ? "#484747" : "#e2e2e2"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnDisabledFill: dark ? "#302f2f" : "#f7f7f7"
    readonly property color btnDisabledText: dark ? "#6f6f6f" : "#a6a6a6"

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
        x: 12
        y: 43.5
        width: 470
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
