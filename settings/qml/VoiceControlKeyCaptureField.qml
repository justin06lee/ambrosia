import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 107
    implicitHeight: 21
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property string shortcutText: ""
    property string placeholderText: "Press keys now"
    signal shortcutEdited(string keys)

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color ink: dk ? "#fafafa" : "#060606"
    readonly property color phInk: dk ? "#9e9e9e" : "#777777"
    readonly property color fieldBg: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"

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
