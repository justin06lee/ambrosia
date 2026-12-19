// macOS 26 Wi-Fi Add Profile Password input row (CWAddProfileDialog-view-450x24-1).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 24
    clip: true

    property bool isDark: Theme.dark
    property string passwordText: ""
    signal passwordEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 60; width: 104
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 172; y: -1; width: 259; height: 26; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.passwordText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
            onTextEdited: {
                root.passwordText = text
                root.passwordEdited(text)
            }
        }
    }
}
