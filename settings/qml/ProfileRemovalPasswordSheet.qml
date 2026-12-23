import QtQuick
import Ambrosia

// Configuration Profile removal password sheet (ProfileRemovalPasswordSheet-win-490x133, 490x157pt).
// Measured against macOS 27.3 ConfigurationProfilesUI ProfileRemovalPasswordSheet in Dark and Light modes.
Item {
    id: root
    implicitWidth: 490
    implicitHeight: 157
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string password: ""

    signal cancelRequested()
    signal removeRequested(string password)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPress: dark ? "#444242" : "#dadada"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 447
        text: "This profile is protected with a password. Enter the profile\nremoval password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.primaryText
    }

    Rectangle {
        x: 19
        y: 59
        width: 452
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            onTextChanged: root.password = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
            clip: true
        }
    }

    Rectangle {
        x: 0
        y: 91.5
        width: 490
        height: 1
        color: root.sepColor
    }

    Rectangle {
        x: 313
        y: 113
        width: 72.5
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
            onClicked: root.cancelRequested()
        }
    }

    Rectangle {
        x: 397.5
        y: 113
        width: 72.5
        height: 24
        radius: 6
        color: remMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Remove"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: remMa
            anchors.fill: parent
            onClicked: root.removeRequested(root.password)
        }
    }
}
