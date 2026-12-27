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
    color: embedded ? (dark ? "#201e1d" : "#f6f6f6") : (dark ? "#242222" : "#ffffff")

    property bool dark: Theme.dark
    property bool embedded: false
    property string label: "Search for:"
    property alias text: input.text
    property alias fieldInput: input

    signal accepted(string query)
    signal edited(string query)
    signal cancelled()

    readonly property color headingInk: dark ? "#dadada" : "#515151"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color inputInk: dark ? "#fafafa" : "#060606"

    Text {
        x: 10; y: 8; height: 15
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
        border.width: input.activeFocus ? 2 : 1
        border.color: input.activeFocus ? Theme.accent.bg : root.fieldBorder

        TextInput {
            id: input
            objectName: "searchForSliceInput"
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
            onTextEdited: root.edited(text)
            onAccepted: root.accepted(text)
            Keys.onEscapePressed: (event) => {
                root.cancelled();
                event.accepted = true;
            }
        }
    }
}
