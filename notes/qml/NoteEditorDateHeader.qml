import QtQuick
import Ambrosia

// Notes editor timestamp header strip, pixel-matched to macOS 27.3 Notes'
// ICMNoteEditorDateView.nib (90×16 pt).
Rectangle {
    id: root

    implicitWidth: 90
    implicitHeight: 16
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property string dateText: "Do not localize"

    readonly property color dateInk: Theme.dark ? "#fbfbfb" : "#050505"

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
