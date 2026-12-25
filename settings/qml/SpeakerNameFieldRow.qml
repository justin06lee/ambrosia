// macOS 27.3 AirPort Utility Speaker Name field row (AirPort Utility.app/NetworkAndDeviceNameNSViewController, 636x32).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 636
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string speakerName: ""
    signal speakerNameEdited(string value)

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 9
        width: 224
        horizontalAlignment: Text.AlignRight
        text: "Speaker Name:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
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
            text: root.speakerName
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: {
                root.speakerName = text
                root.speakerNameEdited(text)
            }
        }
    }
}
