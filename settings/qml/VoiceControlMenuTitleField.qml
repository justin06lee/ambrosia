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

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#fafafa" : "#060606"
    readonly property color phInk: dk ? "#9e9e9e" : "#767676"
    readonly property color fieldBg: dk ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dk ? "#333333" : "#d1d1d1"

    Rectangle { anchors.fill: parent; color: root.bg }

    Rectangle {
        x: 0; y: -1.5; width: parent.width; height: 24; radius: 6
        color: root.fieldBg; border.width: 1; border.color: root.fieldBorder

        Text {
            visible: root.menuTitle.length === 0
            x: 6; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 0.5
            text: root.placeholderText
            color: root.phInk; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.menuTitle
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            clip: true; renderType: Text.NativeRendering
            onTextEdited: { root.menuTitle = text; root.menuTitleEdited(text) }
        }
    }
}
