import QtQuick
import Ambrosia

// Photos Inspector "Add a Keyword" inline token editor, pixel-matched to
// macOS 27.3 Photos' IPXMetadataKeywordTokensController.nib (280×32 pt).
Rectangle {
    id: root

    implicitWidth: 280
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property alias text: input.text
    property string placeholder: "Add a Keyword"

    signal keywordAdded(string keyword)

    readonly property color placeholderInk: dark ? "#dadada" : "#515151"
    readonly property color inputInk: dark ? "#fbfbfb" : "#050505"

    Text {
        x: 11; y: 8.5; width: root.width - 23; height: 15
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
        x: 11; y: 8.5; width: root.width - 23; height: 19
        color: root.inputInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.variableAxes: ({ "opsz": 12 })
        renderType: Text.NativeRendering
        selectByMouse: true
        clip: true
        onAccepted: {
            if (text.trim().length > 0) {
                root.keywordAdded(text.trim());
                text = "";
            }
        }
    }
}
