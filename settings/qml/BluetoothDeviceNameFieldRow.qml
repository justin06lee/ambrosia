import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 362
    implicitHeight: 37
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string deviceName: ""
    signal deviceNameEdited(string name)

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color ink: dk ? "#fafafa" : "#060606"
    readonly property color fieldBg: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 10; y: 12
        text: "Name:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }

    // Input field (51.5, 6, 292.5x26, r=6)
    Rectangle {
        x: 51.5; y: 6; width: 292.5; height: 26; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.deviceName
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            clip: true; renderType: Text.QtRendering
            onTextEdited: { root.deviceName = text; root.deviceNameEdited(text) }
        }
    }
}
