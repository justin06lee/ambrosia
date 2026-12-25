// macOS 27.3 Golden Gate CoreWLAN manual join Password input row (CWManualJoinDialog_SL, 450x24).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 24
    clip: true

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property string password: ""
    property bool showPassword: false
    signal passwordEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20; y: 3.5; width: 144.5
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
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
            Accessible.passwordEdit: echoMode === TextInput.Password
            text: root.password
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e1e1e1" : "#212121"
            font.letterSpacing: Theme.trackingFor(13)
            onTextEdited: {
                root.password = text
                root.passwordEdited(text)
            }
        }
    }
}
