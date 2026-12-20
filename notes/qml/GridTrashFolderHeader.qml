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
    color: Theme.dark ? "#1e1e1e" : "#ffffff"

    property string message: "Notes are available here for 30 days. After that time, notes will be permanently deleted."

    Text {
        x: 0; y: 8; width: root.width; height: 14
        text: root.message
        color: Theme.dark ? "#c8c8c8" : "#424242"
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
