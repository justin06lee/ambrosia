// macOS 27.3 Golden Gate CoreWLAN Create Network Name row (CWCreateDialog_SL, 450x21).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 21
    clip: true

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    property string labelText: "Network Name:"
    property string networkName: ""
    signal networkNameEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 0
        y: 3
        width: 164
        text: root.labelText
        horizontalAlignment: Text.AlignRight
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        font.letterSpacing: Theme.trackingFor(13)
    }

    Rectangle {
        x: 172
        y: -1.5
        width: 259
        height: 24
        radius: 6.5
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.networkName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            selectionColor: root.isDark ? "#2858a0" : "#b3d7ff"
            clip: true
            onTextEdited: {
                root.networkName = text
                root.networkNameEdited(text)
            }
        }
    }
}
