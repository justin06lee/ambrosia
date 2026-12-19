import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 107
    implicitHeight: 21
    width: implicitWidth
    height: implicitHeight
    clip: true

    readonly property bool dk: Theme.dark
    property string shortcutText: ""
    property string placeholderText: "Press keys now"
    signal shortcutEdited(string keys)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color phInk: dk ? "#9e9e9e" : "#767676"
    readonly property color fieldBg: dk ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dk ? "#333333" : "#d1d1d1"

    Rectangle { anchors.fill: parent; color: root.bg }

    Rectangle {
        x: 0; y: -1.5; width: parent.width; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder

        Text {
            visible: root.shortcutText.length === 0
            x: 7; anchors.verticalCenter: parent.verticalCenter
            text: root.placeholderText
            color: root.phInk; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.shortcutText
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            clip: true; renderType: Text.QtRendering
            onTextEdited: { root.shortcutText = text; root.shortcutEdited(text) }
        }
    }
}
