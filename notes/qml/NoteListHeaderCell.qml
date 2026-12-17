import QtQuick
import Ambrosia

// Notes list section header cell, pixel-matched to macOS 26 Notes'
// ICMNoteListHeaderCellView.nib (300×21 pt).
Rectangle {
    id: root

    implicitWidth: 300
    implicitHeight: 21
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string headerText: "Do not localize"

    readonly property color headerInk: Theme.dark ? "#d9d9d9" : "#4e4e4e"

    Text {
        x: 0; y: 2; width: root.width; height: 16
        text: root.headerText
        color: root.headerInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
