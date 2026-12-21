// macOS 27.3 Bluetooth pairing code input row (IOBluetoothUI/IOBluetoothUICollectionView.nib, 274x37).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 274
    implicitHeight: 37

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string pairingCode: "0000"
    signal codeEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        text: "Code:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 48; y: 6; width: 76; height: 26; radius: 6
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.pairingCode
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
            onTextEdited: { root.pairingCode = text; root.codeEdited(text) }
        }
    }
}
