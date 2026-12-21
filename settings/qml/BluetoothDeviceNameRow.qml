// macOS 27.3 Bluetooth device name input row (CoreBluetoothUI.framework/CBDeviceCollectionView.nib, 362x37).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 362
    implicitHeight: 37

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string deviceName: ""
    signal nameEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 51.5; y: 6; width: 292.5; height: 26; radius: 6
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.deviceName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
            onTextEdited: { root.deviceName = text; root.nameEdited(text) }
        }
    }
}
