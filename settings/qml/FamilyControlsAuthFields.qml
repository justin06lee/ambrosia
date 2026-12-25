// FamilyControlsAuthFields — macOS 27.3 SecurityAgentPlugins FamilyControls auth fields (364x53).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 364
    implicitHeight: 53
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string accountName: ""
    property string password: ""

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 23
        y: 6.5
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 68
        y: 1
        width: 296.5
        height: 26
        radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.accountName
            onTextChanged: root.accountName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#ffffff" : "#000000"
            clip: true
            renderType: Text.NativeRendering
        }
    }

    Text {
        x: 1
        y: 35.5
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 68
        y: 31
        width: 296.5
        height: 26
        radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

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
            color: root.dark ? "#ffffff" : "#000000"
            clip: true
            renderType: Text.NativeRendering
        }
    }
}
