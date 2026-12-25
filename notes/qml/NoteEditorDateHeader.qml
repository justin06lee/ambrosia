import QtQuick
import Ambrosia

// Notes editor timestamp header strip, pixel-matched to macOS 27.3 Notes'
// ICMNoteEditorDateView.nib (90×16 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 90
    implicitHeight: 16
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string dateText: "Do not localize"

    readonly property color dateInk: dark ? "#fbfbfb" : "#050505"

    Text {
        x: 0; y: 0.5; width: root.width; height: 16
        text: root.dateText
        color: root.dateInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        clip: true
    }
}
