import QtQuick
import Ambrosia

// Notes list section header cell, pixel-matched to macOS 27.3 Notes'
// ICMNoteListHeaderCellView.nib (300×21 pt).
Rectangle {
    id: root

    implicitWidth: 300
    implicitHeight: 21
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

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
