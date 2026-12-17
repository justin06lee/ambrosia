import QtQuick
import Ambrosia

// Notes gallery grid section header row, pixel-matched to macOS 26 Notes'
// ICMNoteGridSectionHeaderView.nib (500×30 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string title: "Do not localize"

    readonly property color titleInk: Theme.dark ? "#fafafa" : "#060606"

    Text {
        x: 0; y: 15; width: root.width; height: 16
        text: root.title
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
