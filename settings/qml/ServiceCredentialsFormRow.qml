import QtQuick
import Ambrosia

// Service Run-State Admin Credentials form (RestartAuthorization.bundle/ChangeRunState, 394x68pt).
// Pixel-matched against macOS 27.3 ChangeRunState.nib in Dark and Light modes.
Item {
    id: root
    implicitWidth: 394
    implicitHeight: 68
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string userName: ""
    property string password: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 76.5
        y: 9
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.primaryText
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 123
        y: 4
        width: 267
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
            text: root.userName
            onTextChanged: root.userName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.primaryText
            renderType: Text.NativeRendering
            clip: true
        }
    }

    Text {
        x: 54
        y: 43
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.primaryText
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 123
        y: 38
        width: 267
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
            font.variableAxes: ({ opsz: 13 })
            color: root.primaryText
            renderType: Text.NativeRendering
            clip: true
        }
    }
}
