// macOS 27.3 Bluetooth device name input row (CoreBluetoothUI.framework/CBDeviceCollectionView.nib, 362x37).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 362
    implicitHeight: 37

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property bool embedded: false
    property string deviceName: ""
    onDeviceNameChanged: if (nameInput.text !== deviceName) nameInput.text = deviceName
    signal nameEdited(string value)
    signal committed(string value)

    Rectangle {
        anchors.fill: parent
        color: root.embedded ? "transparent" : (root.isDark ? "#1e1e1e" : "#f6f6f6")
    }

    Text {
        anchors.left: parent.left; anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: qsTr("Name:")
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 51.5; y: 6; width: Math.max(120, root.width - 62); height: 26; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            id: nameInput
            objectName: "btDeviceNameInput"
            anchors.fill: parent
            anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.deviceName
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.isDark ? "#fbfbfb" : "#050505"
            renderType: Text.NativeRendering
            onTextEdited: {
                if (!root.embedded)
                    root.deviceName = text;
                root.nameEdited(text);
            }
            onEditingFinished: root.committed(text)
            Keys.onReturnPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.committed(text); event.accepted = true; }
            Keys.onEnterPressed: (event) => { if (inputMethodComposing) { event.accepted = false; return; } root.committed(text); event.accepted = true; }
        }
    }
}
