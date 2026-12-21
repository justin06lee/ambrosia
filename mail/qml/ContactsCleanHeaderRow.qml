import QtQuick
import Ambrosia

// Contacts clean person-list sticky section header row, pixel-matched to
// macOS 27.3 Contacts.app's ABCleanPersonListHeaderCellView.nib (269×24 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string headerTitle: "Header Title"

    implicitWidth: 269
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    Text {
        x: 12; y: 5; width: parent.width - 24; height: 16
        text: root.headerTitle
        color: root.dark ? "#d4d4d4" : "#5c5c5c"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }
}
