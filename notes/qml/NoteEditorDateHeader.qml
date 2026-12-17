import QtQuick
import Ambrosia

// Notes editor timestamp header strip, pixel-matched to macOS 26 Notes'
// ICMNoteEditorDateView.nib (90×16 pt).
Rectangle {
    id: root

    implicitWidth: 90
    implicitHeight: 16
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string dateText: "Do not localize"

    readonly property color dateInk: Theme.dark ? "#fafafa" : "#060606"

    Text {
        x: 0; y: 0; width: root.width; height: 16
        text: root.dateText
        color: root.dateInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
