// macOS 27.3 Golden Gate Wi-Fi Add Profile Password input row (CWAddProfileDialog, 450x24).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 24
    clip: true

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property string passwordText: ""
    signal passwordEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 60; width: 104
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Rectangle {
        x: 172; y: -1; width: 259; height: 26; radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passwordText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            font.letterSpacing: Theme.trackingFor(13)
            onTextEdited: {
                root.passwordText = text
                root.passwordEdited(text)
            }
        }
    }
}
