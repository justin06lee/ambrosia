// macOS 27.3 Golden Gate CoreWLAN manual join Network Name row (CWManualJoinDialog_SL, 450x21).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 21
    clip: true

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property string networkName: ""
    signal networkNameEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20; y: 3; width: 144.5
        horizontalAlignment: Text.AlignRight
        text: "Network Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 172; y: -2.5; width: 259; height: 26; radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.networkName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e1e1e1" : "#212121"
            renderType: Text.QtRendering
            onTextEdited: {
                root.networkName = text
                root.networkNameEdited(text)
            }
        }
    }
}
