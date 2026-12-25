import QtQuick
import Ambrosia

// Notes Gallery Recently Deleted header bar, pixel-matched to macOS 27.3
// Notes' ICMNoteGridTrashFolderHeaderView.nib (500×30 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    property bool matchNib: false
    color: dark ? "#1e1e1e" : "#ffffff"

    property string message: matchNib ? "Do not localize" : "Notes are available here for 30 days. After that time, notes will be permanently deleted."

    Text {
        x: 0; y: 7; width: root.width; height: 16
        text: root.message
        color: root.dark ? "#b5b4b4" : "#4e4e4e"
        renderType: Text.NativeRendering
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ "opsz": 11 })
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
