// macOS 26 Migration Assistant Pairing Code tab pane (Select Source View-Pairing_t0i5-563x187).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 563
    implicitHeight: 187

    property bool isDark: Theme.dark
    property string pairingCode: "123456"

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 0
        y: 1
        width: parent.width
        text: "Make sure the code below is displayed on your other computer and then click Continue."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.QtRendering
    }

    Text {
        x: 0
        y: 53
        text: root.pairingCode
        font.family: Theme.uiFont
        font.pixelSize: 30
        font.weight: Font.Light
        color: root.isDark ? "#fbfbfb" : "#000000"
        renderType: Text.QtRendering
    }
}
