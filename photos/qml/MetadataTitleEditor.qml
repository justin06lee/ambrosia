import QtQuick
import Ambrosia

// Photos Inspector "Add a Title" inline metadata editor, pixel-matched to
// macOS 26 Photos' IPXMetadataEditorTitleViewController.nib (280×21 pt).
Rectangle {
    id: root

    implicitWidth: 280
    implicitHeight: 21
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property alias text: input.text
    property string placeholder: "Add a Title"

    signal committed(string title)

    readonly property color placeholderInk: Theme.dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color inputInk: Theme.dark ? "#fafafa" : "#060606"

    Text {
        x: 11; y: 5; width: root.width - 37; height: 14
        visible: input.text.length === 0
        text: root.placeholder
        color: root.placeholderInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    TextInput {
        id: input
        x: 11; y: 5; width: root.width - 37; height: 14
        color: root.inputInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        selectByMouse: true
        clip: true
        onEditingFinished: root.committed(text)
    }
}
