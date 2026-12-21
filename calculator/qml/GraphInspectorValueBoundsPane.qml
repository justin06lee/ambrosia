import QtQuick
import Ambrosia

// Grapher Color Range Minimum / Maximum Value inspector pane, pixel-matched
// to macOS 27.3 Grapher.app Inspector.nib (300×62 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property string minimumValue: "0"
    property string maximumValue: "0"

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    implicitWidth: 300
    implicitHeight: 62

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    Text { x: 33; y: 10; width: 87; height: 14; text: "Minimum Value:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 125; y: 5; width: 80; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            text: root.minimumValue
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: root.minimumValue = text
        }
    }

    Text { x: 30.5; y: 38; width: 89.5; height: 14; text: "Maximum Value:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 125; y: 33; width: 80; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            text: root.maximumValue
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: root.maximumValue = text
        }
    }
}
