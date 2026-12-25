// macOS 27.3 Golden Gate Migration Assistant Pairing Code tab pane (Select Source View.nib Pairing tab, 563x187).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 563
    implicitHeight: 187

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string pairingCode: "123456"

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 0
        y: 1
        width: parent.width
        text: "Make sure the code below is displayed on your other computer and then click Continue."
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 0
        y: 53
        text: root.pairingCode
        font.family: Theme.uiFont
        font.pixelSize: 30
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 30 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
}
