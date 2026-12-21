import QtQuick
import Ambrosia

// Notes Recently Deleted 30-day retention header row, pixel-matched to
// macOS 27.3 Notes' ICMNoteListRecentlyDeletedHeaderCellView.nib (276×29 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 276
    implicitHeight: 29
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string message: "Do not localize"

    readonly property color messageInk: dark ? "#d1d1d1" : "#3e3e3e"

    Text {
        x: 0; y: 7; width: root.width; height: 15
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.message
        color: root.messageInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        elide: Text.ElideRight
    }
}
