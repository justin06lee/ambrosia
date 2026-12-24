// macOS 27.3 Accessory Name field row — pixel-matched to AirPort Utility's
// NetworkAndDeviceNameNSViewController.nib (636×32 pt) in Dark & Light.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 636
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string accessoryName: ""
    signal accessoryNameEdited(string value)

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color ink: dk ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#3f3e3e" : "#e0e0e0"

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
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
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
            font.variableAxes: ({ "opsz": 13 })
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: {
                root.accessoryName = text
                root.accessoryNameEdited(text)
            }
        }
    }
}
