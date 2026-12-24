import QtQuick
import Ambrosia

// Photos Inspector "Add a Caption" inline metadata editor, pixel-matched to
// macOS 27.3 Photos' IPXMetadataEditorCaptionViewController.nib (280×35 pt).
Rectangle {
    id: root

    implicitWidth: 280
    implicitHeight: 35
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property alias text: input.text
    property string placeholder: "Add a Caption"

    signal committed(string caption)

    readonly property color placeholderInk: dark ? "#dadada" : "#515151"
    readonly property color inputInk: dark ? "#fbfbfb" : "#050505"

    Text {
        x: 8; y: 7.5; width: root.width - 26; height: 15
        visible: input.text.length === 0
        text: root.placeholder
        color: root.placeholderInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ "opsz": 12 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    TextInput {
        id: input
        x: 8; y: 7.5; width: root.width - 26; height: 24
        color: root.inputInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ "opsz": 12 })
        renderType: Text.NativeRendering
        selectByMouse: true
        clip: true
        onEditingFinished: root.committed(text)
    }
}
