import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 135
    implicitHeight: 21
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property string menuTitle: ""
    property string placeholderText: "Enter menu item title"
    signal menuTitleEdited(string title)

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
            visible: root.menuTitle.length === 0
            x: 7; anchors.verticalCenter: parent.verticalCenter
            text: root.placeholderText
            color: root.phInk; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.menuTitle
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            clip: true; renderType: Text.QtRendering
            onTextEdited: { root.menuTitle = text; root.menuTitleEdited(text) }
        }
    }
}
