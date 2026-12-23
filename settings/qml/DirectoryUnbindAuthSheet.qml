import QtQuick
import Ambrosia

// Open Directory Unbind from Active Directory credentials sheet (ODCUnbindFromADSheet-view-319x75, 319x75pt).
// Measured against macOS 27.3 OpenDirectoryConfigUI ODCUnbindFromADSheet in Dark and Light modes.
Item {
    id: root
    implicitWidth: 319
    implicitHeight: 75
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string administrator: ""
    property string password: ""
    property string statusText: ""

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color statusColor: dark ? "#9e9e9e" : "#767676"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: -1
        y: 4
        width: 87.5
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Administrator:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 92.5
        y: -1
        width: 227.5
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
            text: root.administrator
            onTextChanged: root.administrator = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
            clip: true
        }
    }

    Text {
        x: -1
        y: 34
        width: 87.5
        height: 16
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 92.5
        y: 29
        width: 227.5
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
            Accessible.passwordEdit: true
            text: root.password
            onTextChanged: root.password = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
            clip: true
        }
    }

    Text {
        x: 21
        y: 61
        width: 298
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.statusColor
        elide: Text.ElideRight
    }
}
