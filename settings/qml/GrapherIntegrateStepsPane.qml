import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 244
    implicitHeight: 43
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string steps: "20"
    signal stepsEdited(string value)

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e5e5e5" : "#242424"
    readonly property color fieldBg: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 78
        y: 7
        text: "Number of Steps:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 178
        y: 3
        width: 47
        height: 21
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.steps
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 12
            clip: true
            renderType: Text.QtRendering
            onTextEdited: {
                root.steps = text
                root.stepsEdited(text)
            }
        }
    }
}
