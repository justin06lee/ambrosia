import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 636
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property string accessoryName: ""
    signal accessoryNameEdited(string value)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color fieldBg: dk ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dk ? "#333333" : "#d1d1d1"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 9
        width: 224
        horizontalAlignment: Text.AlignRight
        text: "Accessory Name:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 248
        y: 4
        width: 225
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.accessoryName
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            renderType: Text.QtRendering
            onTextEdited: {
                root.accessoryName = text
                root.accessoryNameEdited(text)
            }
        }
    }
}
