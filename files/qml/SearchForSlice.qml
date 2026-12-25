import QtQuick
import Ambrosia

// Finder inline search-query slice, pixel-matched to macOS 27.3 Finder's
// SearchForSlice.nib (272×32 pt).
Rectangle {
    id: root

    implicitWidth: 272
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string label: "Search for:"
    property alias text: input.text

    signal accepted(string query)

    readonly property color headingInk: dark ? "#dadada" : "#515151"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color inputInk: dark ? "#fafafa" : "#060606"

    Text {
        x: 10.5; y: 8; height: 15
        text: root.label
        color: root.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ "opsz": 12 })
        renderType: Text.NativeRendering
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 84; y: 4
        width: Math.max(14, root.width - 93)
        height: 24; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            color: root.inputInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            selectByMouse: true
            clip: true
            onAccepted: root.accepted(text)
        }
    }
}
